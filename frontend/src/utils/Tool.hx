package utils;

import js.html.CanvasElement;
import haxe.ui.components.Canvas;
import js.lib.Uint8Array;
import haxe.ui.containers.Box;
import haxe.ui.containers.TableView;
import js.lib.Promise;
import js.Syntax;
import js.html.Image;
import js.html.svg.SVGElement;
import js.html.SupportedType;
import js.html.DOMParser;
import js.html.Element;

class Tool {
	/**
	 * 計算Map的長度（鍵值對的數量）
	 * @param map 要計算長度的Map對象
	 * @return 返回Map中鍵值對的數量
	 */
	public static function getMapLength(map:Map<Dynamic, Dynamic>):Int {
		var count = 0;
		for (key => value in map) {
			count++;
		}
		return count;
	}

	/**
	 * 根據UID在TableView中選擇對應的項
	 * @param list TableView對象
	 * @param uid 要選擇的項的唯一標識符
	 */
	public static function selectListByUID(list:TableView, uid:String) {
		for (i in 0...list.dataSource.size) {
			if (list.dataSource.get(i).uid == uid) {
				list.selectedIndex = i;
				return;
			}
		}
		list.selectedIndex = -1;
	}

	/**
	 * 根據UID從TableView中獲取對應的項
	 * @param list TableView對象
	 * @param uid 要獲取的項的唯一標識符
	 * @return 返回找到的項，如果未找到則返回null
	 */
	public static function getItemFromListByUID(list:TableView, uid:String) {
		for (i in 0...list.dataSource.size) {
			if (list.dataSource.get(i).uid == uid)
				return list.dataSource.get(i);
		}
		return null;
	}

	/**
	 * 設置Box組件的交互性
	 * @param component 要設置的Box組件
	 * @param interactive 是否可交互
	 */
	public static function setInteractive(component:Box, interactive:Bool) {
		component.styleString = interactive ? "pointer-events: auto;" : "pointer-events: none;";
	}

	// public static function loadSVG() {
	// 	var url = "./assets/testSVG2.svg"; // 本地 SVG 文件的路径
	// 	var request = new XMLHttpRequest();
	// 	request.onreadystatechange = function() {
	// 		if (request.readyState == 4) {
	// 			if (request.status == 200) {
	// 				var svgData = request.responseText;
	// 				displaySVG(svgData);
	// 			} else {
	// 				trace("Error: " + request.status);
	// 			}
	// 		}
	// 	};
	// 	request.open("GET", url, true);
	// 	request.send();
	// }
}
