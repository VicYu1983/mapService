package commands;

import Define.Layer;
import haxe.ui.containers.TableView;

class SelectLayerCommand extends ACommand {
	private var tv_layerList:TableView = null;

	var selectedLayerUID = "";
	var lastSelectedLayerUID = "";

	public function new(mainView) {
		super(mainView);

		this.tv_layerList = mainView.tv_layerList;

		selectedLayerUID = tv_layerList.selectedItem == null ? "" : tv_layerList.selectedItem.uid;
		// lastSelectedLayerUID = mainModel.lastSelectedLayerUID;
	}

	function doRedo() {
		mainView.appendSystemLog("執行選擇標簽，標簽UID:" + selectedLayerUID);

		// mainModel.lastSelectedLayerUID = selectedLayerUID;
	}

	function doUndo() {
		mainView.appendSystemLog("回溯選擇標簽，標簽UID:" + lastSelectedLayerUID);

		// mainModel.lastSelectedLayerUID = lastSelectedLayerUID;
	}
}
