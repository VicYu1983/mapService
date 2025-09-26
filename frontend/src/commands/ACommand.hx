package commands;

abstract class ACommand {
	private var mainModel = MainModel.getInstance();
	private var mainView:MainController = null;

	private var isRedo = false;

	public function new(mainView:MainController) {
		this.mainView = mainView;
	}

	public function redo() {
		if (isRedo)
			return;
		isRedo = true;
		doRedo();
	}

	public function undo() {
		if (!isRedo)
			return;
		isRedo = false;
		doUndo();
	}

	abstract function doRedo():Void;

	abstract function doUndo():Void;
}
