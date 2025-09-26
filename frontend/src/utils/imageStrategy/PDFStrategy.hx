package utils.imageStrategy;

import js.lib.Promise;
import js.html.Element;
import interfaces.AImageStrategy;

class PDFStrategy extends AImageStrategy {
	private var isPDFRendering = false;

	public function transformUpdate(x:Float, y:Float, scale:Float) {
		if (element != null && !isPDFRendering) {
			isPDFRendering = true;

			ImageTool.transformPDF(element.canvas, element.page, x, y, scale).then((success) -> {
				isPDFRendering = false;
			});
		}
	}

	function generateElement(image:String, container:Element):Promise<Dynamic> {
        if (image == "") {
            return Promise.reject("沒有圖片資料");
        }
        return ImageTool.displayPDF(image, container);
	}

    public function getWidth() {
		return element == null ? 0 : element.width;
	}

	public function getHeight() {
		return element == null ? 0 : element.height;
	}
}
