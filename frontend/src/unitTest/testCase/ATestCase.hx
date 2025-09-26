package unitTest.testCase;

abstract class ATestCase {
	final mainModel = MainModel.getInstance();
	var mainView:MainController;

	public function new(mainView) {
		this.mainView = mainView;

		var success = test();
		if (!success) {
			trace(getCaseName() + " " + success);
		}

		mainView.hotkeyCompo.undo();
		success = testUndo();
		if (!success) {
			trace(getCaseName() + " " + success + " (undo)");
		}

		mainView.hotkeyCompo.redo();
		success = testRedo();
		if (!success) {
			trace(getCaseName() + " " + success + " (redo)");
		}
	}

	function getCaseName():String {
		return Type.getClassName(Type.getClass(this));
	}

	abstract function test():Bool;

	abstract function testUndo():Bool;

	abstract function testRedo():Bool;
}
