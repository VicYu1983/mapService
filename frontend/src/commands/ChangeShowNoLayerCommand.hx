package commands;

class ChangeShowNoLayerCommand extends ACommand {
	var oldShowNoLayer = false;
	var newShowNoLayer = false;

	public function new(mainView) {
		super(mainView);

		oldShowNoLayer = mainModel.showNoLayer;
        newShowNoLayer = mainView.btn_showNoLayer.value;
	}

	function doRedo() {
		mainView.appendSystemLog("執行切換無標設備");

        mainView.btn_showNoLayer.value = newShowNoLayer;
        mainModel.showNoLayer = mainView.btn_showNoLayer.value;
    }

	function doUndo() {
		mainView.appendSystemLog("回溯切換無標設備");

        mainView.btn_showNoLayer.value = oldShowNoLayer;
        mainModel.showNoLayer = mainView.btn_showNoLayer.value;
    }
}
