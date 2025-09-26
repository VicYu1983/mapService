package unitTest.testCase;

class RemoveAreaCase extends ATestCase {
	// function getCaseName():String {
	// 	return "測試移除區域";
	// }

	function test():Bool {
		mainView.onAreaListClick(null);
		mainView.hotkeyCompo.removeArea(false);

		return mainView.tv_areaList.dataSource.size == 0;
	}

	function testUndo():Bool {
		return mainView.tv_areaList.dataSource.size == 1;
	}

	function testRedo():Bool {
		return mainView.tv_areaList.dataSource.size == 0;
	}
}
