// Запуск игры: свой профиль, все пакеты перевода в списке модов, затем движок.
#import <Foundation/Foundation.h>
#include <unistd.h>

static NSDictionary *readJSON(NSString *p){
  NSData *d=[NSData dataWithContentsOfFile:p];
  id o=d?[NSJSONSerialization JSONObjectWithData:d options:NSJSONReadingMutableContainers error:NULL]:nil;
  return [o isKindOfClass:NSDictionary.class]?o:nil;
}
static BOOL writeJSON(NSString *p,id o){
  return [[NSJSONSerialization dataWithJSONObject:o options:NSJSONWritingPrettyPrinted error:NULL] writeToFile:p atomically:YES];
}

int main(){@autoreleasepool{
  NSString *suffix=@"Library/Application Support/Heroes III RU";
  // после смены языка игра запускает нас снова, и HOME уже указывает на профиль
  NSString *env=NSProcessInfo.processInfo.environment[@"HOME"];
  NSString *root=[env hasSuffix:suffix]?env:[NSHomeDirectory() stringByAppendingPathComponent:suffix];
  NSString *dir=[root stringByAppendingPathComponent:@"Library/Application Support/vcmi/config"];
  NSFileManager *fm=NSFileManager.defaultManager;
  if(![fm createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:NULL])return 1;

  // все пакеты перевода из приложения; движок сам включает тот, чей язык выбран, а остальные вычёркивает из списка,
  // поэтому при каждом запуске список дополняется заново
  NSString *modsDir=[NSBundle.mainBundle.resourcePath stringByAppendingPathComponent:@"Data/Mods"];
  NSMutableArray *packs=[NSMutableArray array];
  for(NSString *id_ in [[fm contentsOfDirectoryAtPath:modsDir error:NULL] sortedArrayUsingSelector:@selector(compare:)]){
    NSString *json=[NSString stringWithContentsOfFile:[NSString stringWithFormat:@"%@/%@/mod.json",modsDir,id_] encoding:NSUTF8StringEncoding error:NULL];
    if([json rangeOfString:@"\"modType\"\\s*:\\s*\"Translation\"" options:NSRegularExpressionSearch].length)[packs addObject:id_.lowercaseString];
  }
  NSString *mods=[dir stringByAppendingPathComponent:@"modSettings.json"];
  if(![fm fileExistsAtPath:mods]){
    NSArray *all=[@[@"vcmi",@"core"] arrayByAddingObjectsFromArray:packs];
    if(!writeJSON(mods,@{@"activePreset":@"default",@"presets":@{@"default":@{@"mods":all,@"settings":@{}}}}))return 2;
  }else{
    NSDictionary *cfg=readJSON(mods);
    id presets=cfg[@"presets"], name=cfg[@"activePreset"];
    id preset=[presets isKindOfClass:NSDictionary.class]&&[name isKindOfClass:NSString.class]?presets[name]:nil;
    id list=[preset isKindOfClass:NSDictionary.class]?preset[@"mods"]:nil;
    if([list isKindOfClass:NSMutableArray.class]){
      NSUInteger before=[list count];
      for(NSString *pack in packs)if(![list containsObject:pack])[list addObject:pack];
      if([list count]!=before&&!writeJSON(mods,cfg))return 2;
    }
  }

  setenv("HOME",root.fileSystemRepresentation,1);
  NSString *bin=NSBundle.mainBundle.executablePath.stringByDeletingLastPathComponent;
  if(chdir(bin.fileSystemRepresentation))return 3;
  const char *path=[[bin stringByAppendingPathComponent:@"vcmiclient"] fileSystemRepresentation];
  execl(path,path,"--nointro",NULL);return 4;
}}
