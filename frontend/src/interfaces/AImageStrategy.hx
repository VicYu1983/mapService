package interfaces;

import js.lib.Promise;
import js.html.Element;

abstract class AImageStrategy {
	@:isVar
	public var element(default, null):Dynamic;

	var facade:MainController;

	public function new(facade:MainController) {
		this.facade = facade;
	}

	public abstract function transformUpdate(x:Float, y:Float, scale:Float):Void;

	public function displayImage(image:String, container:Element):Promise<Dynamic> {
		return new Promise<Dynamic>((resolve:(value:Dynamic) -> Void, reject:(msg:Dynamic) -> Void) -> {
			generateElement(image, container).then((_element) -> {
				element = _element;
				resolve(true);
			});
		});
	}

	public abstract function getWidth():Int;

	public abstract function getHeight():Int;

	abstract function generateElement(image:String, container:Element):Promise<Dynamic>;
}
