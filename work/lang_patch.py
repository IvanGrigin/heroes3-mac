"""Тестовая правка меню: список языков открывается сам, через 5 секунд выбирается язык из H3_TEST_LANGUAGE (см. work/langwin.sh).
Только для копии work/testapp: python3 work/lang_patch.py && ninja -C work/build vcmiclient && work/totest.sh && git checkout src/client/mainmenu"""
import subprocess
show = lambda f: subprocess.run(['git','show','HEAD:'+f],capture_output=True,text=True,check=True).stdout
p='src/client/mainmenu/CMainMenu.cpp'; s=show(p); a="	menu->switchToTab(menu->getActiveTab());\n"; assert s.count(a)==1
s=s.replace(a,a+"""	if(const char * test = getenv("H3_TEST_LANGUAGE"))
	{
		auto window = std::make_shared<CLanguageWindow>();
		ENGINE->windows().pushWindow(window);
		std::thread([window, id = std::string(test)]()
		{
			std::this_thread::sleep_for(std::chrono::seconds(5));
			unsetenv("H3_TEST_LANGUAGE");
			ENGINE->dispatchMainThread([window, id]() { window->testSelect(id); });
		}).detach();
	}
""").replace("void CLanguageWindow::select(","void CLanguageWindow::testSelect(const std::string & id) { select(id); }\n\nvoid CLanguageWindow::select(",1)
open(p,'w').write(s)
p='src/client/mainmenu/CMainMenu.h'; s=show(p)
open(p,'w').write(s.replace("	CLanguageWindow();\n","	CLanguageWindow();\n	void testSelect(const std::string & id);\n",1))
