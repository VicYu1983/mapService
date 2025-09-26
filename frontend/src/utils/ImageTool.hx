package utils;

import js.lib.Uint8Array;
import js.lib.Promise;
import js.Syntax;
import js.html.Image;
import js.html.svg.SVGElement;
import js.html.SupportedType;
import js.html.DOMParser;
import js.html.Element;

class ImageTool {
    /**
	 * 將SVG數據解析並顯示在指定的容器中
	 * @param svgData SVG的原始字符串數據
	 * @param container 用於顯示SVG的HTML元素
	 * @return 返回創建的SVG元素
	 */
	public static function displaySVG(svgData:String, container:Element):SVGElement {
		final parser = new DOMParser();
		final doc = parser.parseFromString(svgData, SupportedType.IMAGE_SVG_XML);
		final svgElement = cast(doc.documentElement, SVGElement);
		container.appendChild(svgElement);
		return svgElement;
	}

	public static function displayPDF(pdfData:String, container:Dynamic, scale:Float = 1):Promise<Dynamic> {
		return new Promise<Dynamic>((resolve:(value:Dynamic) -> Void, reject:(reason:Dynamic) -> Void) -> {
			final buffer = base64ToArrayBuffer(pdfData);
			final typedarray = new Uint8Array(buffer);

			final promise:Dynamic = (Syntax.code("pdfjsLib.getDocument")(typedarray)).promise;

			promise.then((pdf) -> {
				pdf.getPage(1).then((page) -> {
					final viewport = page.getViewport({scale: scale});

					final canvas = Syntax.code("document.createElement")('canvas');
					final context = canvas.getContext("2d");

					canvas.width = Math.max(container.clientWidth, viewport.width);
					canvas.height = Math.max(container.clientHeight, viewport.height);

					final renderContext = {
						canvasContext: context,
						viewport: viewport
					};

					page.render(renderContext).promise.then(() -> {
						container.appendChild(canvas);
						resolve({page: page, canvas: canvas});
					});
				});
			});
		});
	}

	/**
	 * 在指定容器中顯示Base64編碼的圖片，並返回圖片的尺寸
	 * @param base64 Base64編碼的圖片數據
	 * @param container 用於顯示圖片的HTML元素
	 * @return 返回一個Promise，解析為包含圖片寬度和高度的對象
	 */
	public static function displayPNG(base64:String, container:Element) {
		return new Promise<{image:Image, width:Int, height:Int}>((resolve, reject) -> {
			final image = new Image();
			image.src = "data:image/png;base64, " + base64;
			image.onload = () -> {
				resolve({
					image: image,
					width: image.width,
					height: image.height
				});
			};
			image.style.pointerEvents = "none";
			container.appendChild(image);
		});
	}

	public static function arrayBufferToBase64(buffer) {
		var binary = "";
		final bytes = new Uint8Array(buffer);
		final len = bytes.byteLength;
		for (i in 0...len) {
			binary += String.fromCharCode(bytes[i]);
		}
		return Syntax.code("window").btoa(binary);
	}

	public static function base64ToArrayBuffer(base64) {
		final binaryString = Syntax.code("window").atob(base64);
		final len:Int = binaryString.length;
		final bytes = new Uint8Array(len); // 建立 Uint8Array
		for (i in 0...len) {
			bytes[i] = binaryString.charCodeAt(i); // 將字符轉換為 Uint8Array
		}
		return bytes.buffer; // 返回 ArrayBuffer
	}

	/**
	 * 變換SVG元素的視圖框（viewBox）
	 * @param svgElement 要變換的SVG元素
	 * @param x viewBox的x坐標
	 * @param y viewBox的y坐標
	 * @param width viewBox的寬度
	 * @param height viewBox的高度
	 * @param scale 縮放因子
	 */
	public static function transformSVG(svgElement:SVGElement, x:Float, y:Float, width:Int, height:Int, scale:Float):Void {
		var scaleValue = 1.0 / scale;
		var paramString = '${x} ${y} ${scaleValue * width} ${scaleValue * height}';
		svgElement.setAttribute("viewBox", paramString);
	}

	public static function transformPDF(canvas, page, x:Float, y:Float, scale:Float):Promise<Bool> {
		return new Promise<Bool>((resolve:(success:Bool) -> Void, reject:(reason:Dynamic) -> Void) -> {
			final viewport = page.getViewport({scale: 1});

			final context = canvas.getContext("2d");
			context.save();

			context.clearRect(0, 0, canvas.clientWidth, canvas.clientHeight);
			context.translate(-x * scale, -y * scale);
			context.scale(scale, scale);

			final renderContext = {
				canvasContext: context,
				viewport: viewport
			};

			page.render(renderContext).promise.then(() -> {
				context.restore();
				resolve(true);
			});
		});
	}
}