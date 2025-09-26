package unitTest.testCase;

class ClearSelectPointCase extends ATestCase {
	// function getCaseName():String {
	// 	return "測試取消選取點位";
	// }

    var oldSelectIndex = 0;

	function test():Bool {
        oldSelectIndex = mainView.tv_pointList.selectedIndex;
		
		mainView.onBtnClearSelectionClick(null);
		return mainView.tv_pointList.selectedIndex == -1;
	}

	function testUndo():Bool {
		return mainView.tv_pointList.selectedIndex == oldSelectIndex;
	}

	function testRedo():Bool {
		return mainView.tv_pointList.selectedIndex == -1;
	}
}
