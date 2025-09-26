package views;

import haxe.ui.containers.HBox;

@:build(haxe.ui.ComponentBuilder.build("assets/page-changer-view.xml"))
class PageChangerView extends HBox {



	public function new() {
		super();

        disabled = false;
	}

}
