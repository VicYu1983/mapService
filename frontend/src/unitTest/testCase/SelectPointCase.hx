package unitTest.testCase;

class SelectPointCase extends ATestCase {

    var selectedId = 0;
    var oldSelectedId = 0;

	public function new(mainView, selectedId) {
		this.selectedId = selectedId;
		super(mainView);
	}

	// function getCaseName():String {
	// 	return "測試選擇點位";
	// }

	function test():Bool {

        oldSelectedId = mainView.tv_pointList.selectedIndex;
		mainView.tv_pointList.selectedIndex = selectedId;

		// 這個方法裏面呼叫了兩個command，所以這個測試的redo和undo都要自己額外再呼叫一次
		mainView.onPointListClick(null);

		final point = mainModel.getPointByUID(mainView.tv_pointList.selectedItem.uid);
		return point.focus;
	}

	function testUndo():Bool {
		mainView.hotkeyCompo.undo();
		return mainView.tv_pointList.selectedIndex == oldSelectedId;
	}

	function testRedo():Bool {
		mainView.hotkeyCompo.redo();
		return mainView.tv_pointList.selectedIndex == selectedId;
	}
}
