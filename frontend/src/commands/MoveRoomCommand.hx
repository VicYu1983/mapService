package commands;

import views.RoomView;
import Define.Room;

class MoveRoomCommand extends ACommand {
	var editRooms:Map<String, Room> = [];
	var oldRooms:Map<String, Room> = [];
	var dir = 0;
	var distance = 1;

	public function new(mainView, dir = 0, distance = 1) {
		super(mainView);

		this.dir = dir;
		this.distance = distance;

		for (index => value in mainView.roomViews) {
			if (value.model.focus) {
				editRooms.set(value.model.uid, mainModel.getRoomByUID(value.model.uid));
				oldRooms.set(value.model.uid, mainModel.getRoomByUID(value.model.uid));
			}
		}
	}

	function doRedo() {
		for (key => value in editRooms) {
			if (value.focus) {
				switch (dir) {
					case 0:
						value.y -= this.distance;
					case 1:
						value.x += this.distance;
					case 2:
						value.y += this.distance;
					case 3:
						value.x -= this.distance;
				}
			}
		}
		mainModel.editRooms(editRooms);
	}

	function doUndo() {
		mainModel.editRooms(oldRooms);
	}
}
