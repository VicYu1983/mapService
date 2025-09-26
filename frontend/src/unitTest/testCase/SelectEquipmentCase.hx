package unitTest.testCase;

class SelectEquipmentCase extends ATestCase {
    

    // function getCaseName():String {
    //     return "測試選擇設備";
    // }

    function test():Bool {

        // 測試點擊第一個
        mainView.tv_equipmentList.selectedIndex = 0;

        // 這個方法裏面呼叫了兩個command，所以這個測試的redo和undo都要自己額外再呼叫一次
        mainView.onEquipmentListClick(null);

        final equipment = mainModel.getEquipmentByUID(mainView.tv_equipmentList.selectedItem.uid);
        return equipment.focus;
    }

    function testUndo():Bool {
        mainView.hotkeyCompo.undo();
        return mainView.tv_equipmentList.selectedIndex == -1;
    }

    function testRedo():Bool {
        mainView.hotkeyCompo.redo();
        return mainView.tv_equipmentList.selectedIndex == 0;
    }
}