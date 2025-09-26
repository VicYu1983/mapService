package unitTest;

import commands.SelectPointCommand;
import commands.SelectRoomCommand;
import unitTest.testCase.*;

class TestAll {
	public static function main(mainView:MainController) {
		// test area
		new AddAreaCase(mainView);
		new EditAreaCase(mainView);
		new RemoveAreaCase(mainView);

		// test room
		new AddAreaCase(mainView);
		new AddRoomCase(mainView);
		new SelectRoomCase(mainView);
		new EditRoomCase(mainView);
		new RemoveRoomCase(mainView);
		new RemoveAreaCase(mainView);

		// test equipment
		new AddAreaCase(mainView);
		new AddRoomCase(mainView);
		new SelectRoomCase(mainView);
		new ChangeToEquipmentModeCase(mainView);
		new AddEquipmentCase(mainView);
		new SelectEquipmentCase(mainView);
		new EditEquipmentCase(mainView);
		new RemoveEquipmentCase(mainView);
		new RemoveRoomCase(mainView);
		new RemoveAreaCase(mainView);

		// test point
		new ChangeToRoomModeCase(mainView);
		new AddAreaCase(mainView);
		new AddRoomCase(mainView);
		new SelectRoomCase(mainView);
		new ChangeToEquipmentModeCase(mainView);
		new AddEquipmentCase(mainView);
		new SelectEquipmentCase(mainView);
		new ChangeToPointModeCase(mainView);
		new AddPointCase(mainView);
		new SelectPointCase(mainView, 0);
		new EditPointCase(mainView, "e1", 100, 200);
		new RemovePointCase(mainView);
		new RemoveEquipmentCase(mainView);
		new RemoveRoomCase(mainView);
		new RemoveAreaCase(mainView);
		new ChangeToRoomModeCase(mainView);

		// test two point
		new AddAreaCase(mainView);
		new AddRoomCase(mainView);
		new SelectRoomCase(mainView);
		new ChangeToEquipmentModeCase(mainView);
		new AddEquipmentCase(mainView);
		new SelectEquipmentCase(mainView);
		new ChangeToPointModeCase(mainView);
		new AddPointCase(mainView);
		new ClearSelectPointCase(mainView);
		new SelectPointCase(mainView, 0);
		new EditPointCase(mainView, "e2", 140, 200);
		new ClearSelectPointCase(mainView);
		new AddPointCase(mainView);
		new SelectPointCase(mainView, 1);
		new EditPointCase(mainView, "e3", 160, 200);
		mainView.isShiftDown = true;
		new SelectPointCase(mainView, 0);
		mainView.isShiftDown = false;
		new EditPointCase(mainView, "sameName", 300, 300);
		new RemovePointCase(mainView);
		new RemoveEquipmentCase(mainView);
		new RemoveRoomCase(mainView);
		new RemoveAreaCase(mainView);
		new ChangeToRoomModeCase(mainView);


		trace("測試驅動完畢");
	}
}
