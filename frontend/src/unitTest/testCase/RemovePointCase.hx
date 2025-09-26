package unitTest.testCase;

class RemovePointCase extends ATestCase{
    // function getCaseName():String {
    //     return "測試移除點位";
    // }

    var oldPointCount = 0;

    function test():Bool {
        oldPointCount = mainView.tv_pointList.dataSource.size;
        mainView.hotkeyCompo.removePoint(false);
        return mainView.tv_pointList.dataSource.size == 0;
    }

    function testUndo():Bool {
        return mainView.tv_pointList.dataSource.size == oldPointCount;
    }

    function testRedo():Bool {
        return mainView.tv_pointList.dataSource.size == 0;
    }
}