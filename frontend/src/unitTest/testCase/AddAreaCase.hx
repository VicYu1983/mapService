package unitTest.testCase;

import haxe.Exception;

class AddAreaCase extends ATestCase {
	function test() {
		mainView.hotkeyCompo.addArea();

        return mainView.tv_areaList.dataSource.size == 1;
	}

	function testUndo() {
        return mainView.tv_areaList.dataSource.size == 0;
	}

	function testRedo() {
        return mainView.tv_areaList.dataSource.size == 1;
	}

    // function getCaseName() {
    //     return "測試新增區域";
    // }
}
