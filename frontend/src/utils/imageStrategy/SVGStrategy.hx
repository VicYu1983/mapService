package utils.imageStrategy;

import js.lib.Promise;
import js.html.Element;
import interfaces.AImageStrategy;

class SVGStrategy extends AImageStrategy {
	public function generateElement(image:String, container:Element):Promise<Dynamic> {
		if (image == "") {
			return Promise.reject("沒有圖片資料");
		}
		return Promise.resolve(ImageTool.displaySVG(image, container));
	}

	public function transformUpdate(x:Float, y:Float, scale:Float) {
		if (element != null) {
			ImageTool.transformSVG(element, x, y, element.clientWidth, element.clientHeight, scale);
		}
	}

	public function getWidth() {
		return element == null ? 0 : element.clientWidth;
	}

	public function getHeight() {
		return element == null ? 0 : element.clientHeight;
	}
}
