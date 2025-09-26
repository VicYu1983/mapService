package unitTest.testCase;

class RemoveEquipmentCase extends ATestCase {
	// function getCaseName():String {
	// 	return "測試移除設備";
	// }

	function test():Bool {
		mainView.hotkeyCompo.removeEquipment(false);
		return mainView.tv_equipmentList.dataSource.size == 0;
	}

	function testUndo():Bool {
		return mainView.tv_equipmentList.dataSource.size == 1;
	}

	function testRedo():Bool {
		return mainView.tv_equipmentList.dataSource.size == 0;
	}
}
