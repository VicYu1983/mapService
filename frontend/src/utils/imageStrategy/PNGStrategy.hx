package utils.imageStrategy;

import js.lib.Promise;
import js.html.Element;
import interfaces.AImageStrategy;

class PNGStrategy extends AImageStrategy {
	public function transformUpdate(x:Float, y:Float, scale:Float) {
		if (element == null)
			return;

		element.image.style.transformOrigin = "0 0";
		element.image.style.transform = "translate(" + -x * scale + "px, " + -y * scale + "px) scale(" + scale + ")";
	}

	public function getWidth():Int {
		return element.image.width;
	}

	public function getHeight():Int {
		return element.image.height;
	}

	function generateElement(image:String, container:Element):Promise<Dynamic> {
		if (image == "") {
			return Promise.reject("沒有圖片資料");
		}
		return ImageTool.displayPNG(image, container);
	}
}
