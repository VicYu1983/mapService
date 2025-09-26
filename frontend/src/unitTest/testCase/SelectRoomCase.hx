package unitTest.testCase;

class SelectRoomCase extends ATestCase {
    

    // function getCaseName():String {
    //     return "測試選擇場所";
    // }

    function test():Bool {

        // 測試點擊第一個
        mainView.tv_roomList.selectedIndex = 0;

        // 這個方法裏面呼叫了兩個command，所以這個測試的redo和undo都要自己額外再呼叫一次
        mainView.onRoomListClick(null);

        final room = mainModel.getRoomByUID(mainView.tv_roomList.selectedItem.uid);
        return room.focus;
    }

    function testUndo():Bool {
        mainView.hotkeyCompo.undo();
        return mainView.tv_roomList.selectedIndex == -1;
    }

    function testRedo():Bool {
        mainView.hotkeyCompo.redo();
        return mainView.tv_roomList.selectedIndex == 0;
    }
}