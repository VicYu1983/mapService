package;

import haxe.ui.Toolkit;
import haxe.ui.HaxeUIApp;

// 公司本來在用的版本，拿來參考
// http://192.168.0.11:3003/home/A090
class Main {
	public static function main() {
		var app = new HaxeUIApp();
		app.ready(function() {
			final controller = new MainController();
			app.addComponent(controller);

			app.start();

			Toolkit.theme = "Dark";
		});
	}
}
