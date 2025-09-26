package commands;

class AddAreaCommand extends ACommand {
	private var uid = "";

	public function new(mainView) {
		super(mainView);

		this.uid = mainModel.getUID();
	}

	function doRedo() {
		mainView.appendSystemLog("執行新增區域，區域UID:" + uid);

		final area = mainModel.generateArea(uid, "區域");
		mainModel.addArea(area);
	}

	function doUndo() {
		mainView.appendSystemLog("回溯新增區域，區域UID:" + uid);

		mainModel.removeArea(uid);
	}
}
