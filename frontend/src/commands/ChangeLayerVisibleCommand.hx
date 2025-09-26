package commands;

import haxe.ui.containers.TableView;
import Define.Layer;

class ChangeLayerVisibleCommand extends ACommand {
	var newLayers:Map<String, Layer> = new Map();
	var oldLayers:Map<String, Layer> = new Map();

	public function new(mainView, type = 0) {
		super(mainView);

		oldLayers = mainModel.getLayers();
		newLayers = mainModel.getLayers();

		switch (type) {
			// 經由畫面點擊標簽
			case 0:
				for (i in 0...mainView.tv_layerList.dataSource.size) {
					var item = mainView.tv_layerList.dataSource.get(i);
					newLayers.get(item.uid).visible = item.visible;
				}
			// 點擊選擇全部標簽
			case 1:
				for (key => value in newLayers) {
					value.visible = true;
				}
			// 點擊取消全部標簽
			case 2:
				for (key => value in newLayers) {
					value.visible = false;
				}
		}
	}

	function doRedo() {
		mainView.appendSystemLog("執行標簽顯示切換");

		mainModel.editLayers(newLayers);
	}

	function doUndo() {
		mainView.appendSystemLog("回溯標簽顯示切換");

		mainModel.editLayers(oldLayers);
	}
}
