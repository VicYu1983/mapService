package views;

import js.html.Image;
import utils.Tool;
import utils.ImageTool;
import js.html.TextDecoder;
import js.html.TextEncoder;
import js.html.FileReader;
import js.Syntax;
import haxe.ui.containers.dialogs.Dialogs.SelectedFileInfo;
import haxe.ui.events.UIEvent;
import haxe.ui.containers.dialogs.Dialog;

@:build(haxe.ui.ComponentBuilder.build("assets/editArea-view.xml"))
class EditAreaView extends Dialog {
	public static var ON_FILE_SELECT = "ON_FILE_SELECT";

	private var selectfile:SelectedFileInfo = null;

	private var tempName = "";
	private var tempBytes:Dynamic;
	private var tempWidth = 0;
	private var tempHeight = 0;
	private var tempIsSVG = false;
	private var tempIsPDF = false;
	private var tempIsPNG = false;

	@:isVar
	public var areaModel(default, set):Define.Area;

	function set_areaModel(areaModel:Define.Area):Define.Area {
		this.areaModel = areaModel;

		tempBytes = areaModel.bytes;
		tempWidth = areaModel.width;
		tempHeight = areaModel.height;

		lbl_uid.text = "UID: " + areaModel.uid;

		pro_area_name.value = areaModel.name;
		pro_area_floor.value = areaModel.floor;

		if (areaModel.bytes.length > 0) {
			if (areaModel.isSVG) {
				displaySVG(areaModel.bytes);
			}
			if (areaModel.isPDF) {
				displayPDF(areaModel.bytes);
			}
			if (areaModel.isPNG) {
				displayPNG(areaModel.bytes);
			}
		}

		return areaModel;
	}

	// function onFileLoaded(e) {
	// 	tempBytes = e.target.result;
	// 	displayPDF(tempBytes);
	// 	// displaySVG(tempBytes);
	// }

	public function new() {
		super();

		// js原生的檔案瀏覽器方法
		final input:Dynamic = Syntax.code("document.createElement")("input");
		input.type = "file";
		input.accept = ".pdf, .svg, .png, .jpg";
		input.oninput = (e) -> {
			var files = e.target.files;
			if (files.length < 1) {
				return;
			}
			var file:Dynamic = files[0];
			var reader = new FileReader();
			reader.onload = (e) -> {
				final buffer = e.target.result;

				switch (file.type) {
					case "image/png":
						tempBytes = ImageTool.arrayBufferToBase64(buffer);
						displayPNG(tempBytes);
					case "image/jpeg":
						tempBytes = ImageTool.arrayBufferToBase64(buffer);
						displayPNG(tempBytes);
					case "application/pdf":
						tempBytes = ImageTool.arrayBufferToBase64(buffer);
						displayPDF(tempBytes);
					case "image/svg+xml":
						final decoder = new TextDecoder();
						final byteString = decoder.decode(buffer);
						tempBytes = byteString;
						displaySVG(tempBytes);
					case _:
						trace("不支援的格式");
				}
			};
			// reader.readAsBinaryString(file);
			reader.readAsArrayBuffer(file);
		};

		btn_loadImage.onClick = function(e) {
			// js原生的方法
			input.click();

			// 以下的代碼在mac m1無法正確運作，改爲用js原生的呼叫方式
			// var dialog = new OpenFileDialog();
			// dialog.options = {
			// 	readContents: true,
			// 	title: "Open Image File",
			// 	readAsBinary: true,
			// 	extensions: [{label: "Image Files", extension: "svg,png,jpg,jpeg"}]
			// };
			// dialog.onDialogClosed = function(event) {
			// 	if (event.button == DialogButton.OK) {
			// 		if (dialog.selectedFiles.length > 0) {
			// 			selectfile = dialog.selectedFiles[0];

			// 			final isSVG = selectfile.name.indexOf(".svg") > -1;
			// 			if (isSVG) {
			// 				tempBytes = selectfile.bytes.toString();
			// 				trace(tempBytes);
			// 				displaySVG(selectfile.bytes.toString());
			// 			} else {
			// 				final base64String = "data:image/png;base64, " + Base64.encode(selectfile.bytes);
			// 				tempBytes = base64String;
			// 				displayPNG(base64String);
			// 			}
			// 		}
			// 	}
			// }
			// dialog.show();
		}

		btn_confirm.onClick = function(e) {
			final area = MainModel.getInstance().getAreaByUID(areaModel.uid);
			area.name = pro_area_name.value;
			area.floor = pro_area_floor.value;
			area.bytes = tempBytes;
			area.width = tempWidth;
			area.height = tempHeight;
			area.isSVG = tempIsSVG;
			area.isPDF = tempIsPDF;
			area.isPNG = tempIsPNG;

			dispatch(new UIEvent(ON_FILE_SELECT, false, area));
			removeAllListeners();
			hide();
		}
	}

	override function show() {
		super.show();

		MainModel.getInstance().isHotkeyEnabled = false;
	}

	override function hide() {
		super.hide();

		MainModel.getInstance().isHotkeyEnabled = true;
	}

	private function clearImage() {
		for (i in 0...box_image.element.children.length) {
			box_image.element.children[i].remove();
		}
	}

	private function displayPNG(base64String:String) {
		clearImage();

		ImageTool.displayPNG(base64String, box_image.element).then((params:Dynamic) -> {
			tempWidth = params.width;
			tempHeight = params.height;

			box_image.height = params.height * .1;
			params.image.width = box_image.width;
			params.image.height = box_image.height;

			params.image.style.position = "relative";
			params.image.style.left = "20px;";
			params.image.style.top = "20px;";
		});

		tempIsPDF = false;
		tempIsSVG = false;
		tempIsPNG = true;
	}

	// 将字符串转为 Uint8Array
	function stringToUint8Array(str) {
		var encoder = new TextEncoder();
		return encoder.encode(str);
	}

	private function displayPDF(data:String) {
		clearImage();

		final scale = .2;
		ImageTool.displayPDF(data, box_image.element, scale).then((params:{page:Dynamic, canvas:Dynamic}) -> {
			box_image.height = params.canvas.height;

			tempWidth = Math.floor(params.canvas.width * (1 / scale));
			tempHeight = Math.floor(params.canvas.height * (1 / scale));
		});

		tempIsSVG = false;
		tempIsPDF = true;
		tempIsPNG = false;
	}

	private function displaySVG(svgData:String) {
		clearImage();

		var svg = ImageTool.displaySVG(svgData, box_image.element);

		// 很奇怪，只有經過讀取進來的svg才能獲取到clientWidth
		// 所以這裏有分支，如果clientWidth為0代表是已經讀取過了，areaModel會記錄到
		if (svg.clientWidth != 0) {
			tempWidth = svg.clientWidth;
			tempHeight = svg.clientHeight;
			transformSVG(svg, tempWidth, tempHeight);
		} else {
			transformSVG(svg, areaModel.width, areaModel.height);
		}
		tempIsSVG = true;
		tempIsPDF = false;
		tempIsPNG = false;
	}

	private function transformSVG(svg, width, height) {
		var scale = .1;
		ImageTool.transformSVG(svg, 0, 0, width, height, scale);
		box_image.height = height * scale;
	}
}
