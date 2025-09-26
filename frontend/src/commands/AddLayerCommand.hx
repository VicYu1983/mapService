package commands;

class AddLayerCommand extends ACommand {
	private var uid = "";
	private var name = "";
	private var color:Int = 0xff0000;

	var lastSelectedLayerUID = "";

	public function new(mainView) {
		super(mainView);

		uid = mainModel.getUID();
		name = "圖層_" + uid;

		// lastSelectedLayerUID = mainModel.lastSelectedLayerUID;
	}

	function doRedo():Void {
		mainView.appendSystemLog("執行新增標簽，標簽UID:" + uid);
		
		final newLayer = mainModel.generateLayer(uid, name);
		newLayer.visible = true;
		newLayer.color = color;
		mainModel.addLayer(newLayer);

		// mainModel.lastSelectedLayerUID = newLayer.uid;
	}

	function doUndo():Void {
		mainView.appendSystemLog("回溯新增標簽，標簽UID:" + uid);

		mainModel.removeLayerByUID(uid);

		// mainModel.lastSelectedLayerUID = lastSelectedLayerUID;
	}
}
