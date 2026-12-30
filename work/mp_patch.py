"""Тестовая правка меню: игра сама создаёт сетевую партию и ходит (см. work/mp.sh). Только для копии work/testapp.
python3 work/mp_patch.py && ninja -C work/build vcmiclient && work/totest.sh && git checkout src/client/mainmenu"""
import subprocess
day='me->cb->getCalendar().getCurrentDay()'
s=subprocess.run(['git','show','HEAD:src/client/mainmenu/CMainMenu.cpp'],capture_output=True,text=True,check=True).stdout
a="	menu->switchToTab(menu->getActiveTab());\n"
s=s.replace(a,a+"""	if(const char * role = getenv("H3_TEST_MP"))
	{
		const bool host = std::string(role) != "guest";
		const bool hotseat = std::string(role) == "hotseat";
		unsetenv("H3_TEST_MP");
		std::thread([host, hotseat]()
		{
			auto wait = [](int s){ std::this_thread::sleep_for(std::chrono::seconds(s)); };
			auto run = [](std::function<void()> f){ ENGINE->dispatchMainThread([f](){ try { f(); } catch(const std::exception & e) { logGlobal->error("MPTEST exception %s", e.what()); } }); };
			wait(host ? 1 : 5);
			run([host, hotseat](){ CMainMenu::openLobby(ESelectionScreen::newGame, host, hotseat ? std::vector<std::string>{"Первый", "Второй"} : std::vector<std::string>{host ? "Host" : "Guest"}, ELoadMode::MULTI, false, hotseat, host ? "" : "127.0.0.1", 3030); });
			if(!host)
			{
				wait(2);
				// same as the accept button of the room window
				run([](){ ENGINE->windows().popWindows(1); GAME->server().connectToServer("127.0.0.1", 3030); });
			}
			if(host)
			{
				wait(9);
				run([](){ for(const auto & p : GAME->server().playerNames) logGlobal->warn("MPTEST lobby player %s", p.second.name); GAME->server().sendStartGame(); });
			}
			for(int i = 0; i < 22; ++i)
			{
				wait(1);
				run([host](){
					auto * me = GAME->interface();
					// same as the button of the "player turn" window
					if(auto info = ENGINE->windows().topWindow<CInfoWindow>()) { info->close(); return; }
					if(!me || !me->makingTurn) return;
					const int day = DAYEXPR;
					logGlobal->warn("MPTEST %s turn, day %d, player %s", host ? "host" : "guest", day, me->playerID.toString());
					if(host && day == 3) me->cb->save("Saves/mptest", false);
					me->cb->endTurn();
				});
			}
		}).detach();
	}
""".replace('DAYEXPR',day))
s=s.replace('#include "../../lib/modding/ModDescription.h"\n','#include "../../lib/modding/ModDescription.h"\n#include "../../lib/callback/CCallback.h"\n',1)
open('src/client/mainmenu/CMainMenu.cpp','w').write(s)
