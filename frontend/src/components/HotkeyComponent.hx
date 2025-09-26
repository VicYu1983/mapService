package components;

import commands.ClearSelectEquipmentCommand;
import commands.ClearSelectPointCommand;
import commands.AlignPointCommand;
import commands.AlignEquipmentCommand;
import commands.SelectEquipmentCommand;
import commands.SelectPointCommand;
import commands.ChangeEditModeCommand;
import commands.ChangeShowNoLayerCommand;
import haxe.ui.events.UIEvent;
import commands.MovePointCommand;
import commands.MoveEquipmentCommand;
import commands.MoveRoomCommand;
import unitTest.TestAll;
import format.csv.Reader;
import format.csv.Data.Record;
import commands.ChangeLayerVisibleCommand;
import commands.RemoveLayerCommand;
import commands.AddLayerCommand;
import commands.RemoveAreaCommand;
import commands.RemoveAreaCommand;
import commands.AddAreaCommand;
import commands.RemoveRoomCommand;
import commands.RemovePointCommand;
import commands.RemoveEquipmentCommand;
import js.html.CustomEvent;
import haxe.ui.events.MouseEvent;
import commands.AddPointCommand;
import commands.BatchEditPointCommand;
import Define.Point;
import commands.AddEquipmentCommand;
import commands.BatchEditEquipmentCommand;
import Define.Equipment;
import commands.AddRoomCommand;
import commands.BatchEditRoomCommand;
import Define.Room;
import commands.CommandManager;
import js.html.EventTarget;
import interfaces.IEventTarget;

class HotkeyComponent implements IEventTarget {

	public final evt:EventTarget = new EventTarget();

	private final mainModel:MainModel = MainModel.getInstance();

	private final commandManager:CommandManager = CommandManager.getInstance();
	var mainController:MainController;

	public function new(controller:MainController) {
		mainController = controller;

		mainController.btn_duplicate.onClick = onBtnDuplicateClick;
		mainController.btn_remove.onClick = onBtnRemoveClick;
        mainController.btn_addArea.onClick = onBtnAddAreaClick;
        mainController.btn_editArea.onClick = onBtnEditAreaClick;
        mainController.btn_removeArea.onClick = onBtnRemoveAreaClick;
        mainController.btn_addLayer.onClick = onBtnAddLayerClick;
		mainController.btn_editLayer.onClick = onBtnEditLayerClick;
		mainController.btn_removeLayer.onClick = onBtnRemoveLayerClick;
		mainController.btn_selectAllLayer.onClick = onBtnSelectAllLayerClick;
		mainController.btn_clearAllLayer.onClick = onBtnClearAllLayerClick;
        mainController.btn_undo.onClick = onBtnUndoClick;
		mainController.btn_redo.onClick = onBtnRedoClick;
        mainController.btn_open.onClick = onBtnOpenClick;
		mainController.btn_import.onClick = onBtnImportClick;
		mainController.btn_importCSV.onClick = onBtnImportCSVClick;
		mainController.btn_save.onClick = onBtnSaveClick;
		mainController.btn_clear.onClick = onBtnNewFileClick;
		mainController.btn_openCloud.onClick = onBtnOpenCloudClick;
		mainController.btn_clearLog.onClick = onBtnClearLogClick;
		mainController.btn_editEquipment.onClick = onBtnEditEquipmentClick;
		mainController.btn_showNoLayer.onClick = onBtnShowNoLayerClick;
		mainController.btn_selectChildren.onClick = onBtnSelectChildrenClick;
		mainController.btn_horiSeperate.onClick = onBtnHoriSeperateClick;
		mainController.btn_vertSeperate.onClick = onBtnVertSeperateClick;
		mainController.opt_equipmentMode.onClick = onOptEquipmentModeClick;
		mainController.opt_roomMode.onClick = onOptRoomModeClick;
		mainController.opt_pointMode.onClick = onOptPointModeClick;

		mainController.btn_runTest.onClick = function(e) {
			TestAll.main(mainController);
		}
	}

	function onOptEquipmentModeClick(e) {
		changeToEquipmentMode();
	}

	function onOptRoomModeClick(e) {
		changeToRoomMode();
	}

	function onOptPointModeClick(e) {
		changeToPointMode();
	}

	function onBtnHoriSeperateClick(e) {
		horiSeperate();
	}

	function onBtnVertSeperateClick(e) {
		vertiSeperate();
	}

	function onBtnSelectChildrenClick(e) {
		selectChild();
	}

	function onBtnEditEquipmentClick(e) {
		editEquipment();
	}

	function onBtnShowNoLayerClick(e:UIEvent) {
		commandManager.addCommand(new ChangeShowNoLayerCommand(mainController));
	}

    function onBtnClearLogClick(e) {
		mainController.clearSystemLog();
	}

    function onBtnOpenCloudClick(e) {
		mainController.openFileListView();
	}

    function onBtnNewFileClick(e) {
        clearAll();
	}

    function onBtnSaveClick(e) {
		save();
	}

    function onBtnImportCSVClick(e) {
		mainController.openDialogAndSelectFile(function(obj) {
			final csv:Array<Record> = Reader.parseCsv(obj);
			mainController.importFromCSV(csv);
		});
	}

    function onBtnOpenClick(e) {
        openFile();
	}

    function onBtnImportClick(e) {
        importFile();
	}

    function onBtnUndoClick(e) {
        undo();
	}

	function onBtnRedoClick(e) {
        redo();
	}

    function onBtnSelectAllLayerClick(e) {
		commandManager.addCommand(new ChangeLayerVisibleCommand(mainController, 1));
	}

	function onBtnClearAllLayerClick(e) {
		commandManager.addCommand(new ChangeLayerVisibleCommand(mainController, 2));
	}

    function onBtnRemoveLayerClick(e) {
        removeLayer();
	}

    function onBtnEditLayerClick(e) {
		mainController.openEditLayerView();
	}

    function onBtnAddLayerClick(e) {
		commandManager.addCommand(new AddLayerCommand(mainController));
	}

    function onBtnRemoveAreaClick(e:MouseEvent) {
        removeArea();
	}

    function onBtnEditAreaClick(e) {
		mainController.openEditAreaView();
	}

	function onBtnDuplicateClick(e:MouseEvent) {
		duplicate();
	}

	function onBtnRemoveClick(e) {
		remove();
	}

    function onBtnAddAreaClick(e) {
        addArea();
    }

	function onBtnRemoveRoomClick(e) {
		removeRoom();
	}

	function onBtnRemoveEquipmentClick(e) {
		removeEquipment();
	}

	function onBtnRemovePointClick(e) {
		removePoint();
	}

	function horiSeperate(){
		if (mainModel.isEquipmentPage()) {
			commandManager.addCommand(new AlignEquipmentCommand(mainController, true, true));
		}
		if (mainModel.isPointPage()) {
			commandManager.addCommand(new AlignPointCommand(mainController, true, true));
		}
	}

	function vertiSeperate(){
		if (mainModel.isEquipmentPage()) {
			commandManager.addCommand(new AlignEquipmentCommand(mainController, false, true));
		}
		if (mainModel.isPointPage()) {
			commandManager.addCommand(new AlignPointCommand(mainController, false, true));
		}
	}

	function selectChild(){
		// 先處理設備，因爲有先後問題
		if (mainModel.isEquipmentPage()) {
			final selects:Map<String, Point> = [];
			for (index => value in mainController.equipmentViews) {
				if (value.model.focus) {
					final equipment = mainModel.getEquipmentByUID(value.model.uid);
					if (equipment == null)
						return;

					for (index => pointUID in equipment.points) {
						final point = mainModel.getPointByUID(pointUID);
						if (!point.followEquipment) {
							selects.set(point.uid, point);
						}
					}
				}
			}

			commandManager.addCommand(new ChangeEditModeCommand(mainController, 2));
			commandManager.addCommand(new SelectPointCommand(mainController, selects, mainController.isShiftDown));
		}

		// 再處理場所
		if (mainModel.isRoomPage()) {
			final selects:Map<String, Equipment> = [];
			for (index => value in mainController.roomViews) {
				if (value.model.focus) {
					final room = mainModel.getRoomByUID(value.model.uid);
					if (room == null)
						return;

					for (index => equipmentUID in room.equipments) {
						final equipment = mainModel.getEquipmentByUID(equipmentUID);
						selects.set(equipment.uid, equipment);
					}
				}
			}

			commandManager.addCommand(new ChangeEditModeCommand(mainController, 1));
			commandManager.addCommand(new SelectEquipmentCommand(mainController, selects, mainController.isShiftDown));
		}
	}

	function duplicate() {
		if (mainModel.isRoomPage()) {
			final addRooms = [];
			final editRooms:Map<String, Room> = [];
			final rooms = mainModel.getRooms();
			for (key => room in rooms) {
				if (room.focus) {
					room.uid = mainModel.getUID();
					room.equipments = [];
					room.focus = true;
					addRooms.push(room);

					final editRoom = mainModel.getRoomByUID(key);
					editRoom.focus = false;
					editRooms.set(key, editRoom);
				}
			}
			commandManager.addCommand(new BatchEditRoomCommand(mainController, editRooms));
			commandManager.addCommand(new AddRoomCommand(mainController, addRooms));
		}
		if (mainModel.isEquipmentPage()) {
			final addEquipments = [];
			final editEquipments:Map<String, Equipment> = [];
			final equipments = mainModel.getEquipments();
			for (key => equipment in equipments) {
				if (equipment.focus) {
					equipment.uid = mainModel.getUID();
					equipment.points = [];
					equipment.focus = true;
					addEquipments.push(equipment);

					final editEquipment = mainModel.getEquipmentByUID(key);
					editEquipment.focus = false;
					editEquipments.set(key, editEquipment);
				}
			}
			commandManager.addCommand(new BatchEditEquipmentCommand(mainController, editEquipments, true, [], [], []));
			commandManager.addCommand(new AddEquipmentCommand(mainController, addEquipments));
		}
		if (mainModel.isPointPage()) {
			final addPoints:Array<Point> = [];
			final editPoints:Map<String, Point> = [];
			final points = mainModel.getPoints();
			for (key => point in points) {
				if (point.focus) {
					point.uid = mainModel.getUID();
					point.focus = true;
					addPoints.push(point);

					final editPoint = mainModel.getPointByUID(key);
					editPoint.focus = false;
					editPoints.set(key, editPoint);
				}
			}
			commandManager.addCommand(new BatchEditPointCommand(mainController, editPoints));
			commandManager.addCommand(new AddPointCommand(mainController, addPoints));
		}
	}

	public function changeToEquipmentMode(){
		// 只有被選到時會被觸發onChange。真是奇怪
		commandManager.addCommand(new ClearSelectPointCommand(mainController));
		commandManager.addCommand(new ChangeEditModeCommand(mainController, 1));
	}

	public function changeToRoomMode(){
		// 只有被選到時會被觸發onChange。真是奇怪
		commandManager.addCommand(new ClearSelectEquipmentCommand(mainController));
		commandManager.addCommand(new ChangeEditModeCommand(mainController, 0));
	}

	public function changeToPointMode(){
		// 只有被選到時會被觸發onChange。真是奇怪
		commandManager.addCommand(new ChangeEditModeCommand(mainController, 2));
	}

	public function editEquipment(){
		final item = mainController.tv_equipmentList.selectedItem;
		if (item == null)
			return;

		final model = mainModel.getEquipmentByUID(item.uid);
		if (model == null)
			return;

		final models = new Map<String, Equipment>();
		models.set(model.uid, model);

		mainController.openEditEquipmentView(models);
	}

	public function remove() {
		if (mainModel.isRoomPage()) {
			onBtnRemoveRoomClick(null);
		}
		if (mainModel.isEquipmentPage()) {
			onBtnRemoveEquipmentClick(null);
		}
		if (mainModel.isPointPage()) {
			onBtnRemovePointClick(null);
		}
	}

    public function removeArea(question = true){
        final area = mainController.tv_areaList.selectedItem;
		if (area == null)
			return;
        if(!question){
            commandManager.addCommand(new RemoveAreaCommand(mainController, area.uid));
            return;
        }
		mainController.openQuestion("確定刪除所選區域嗎？", "確定刪除所選區域嗎？", () -> {
            commandManager.addCommand(new RemoveAreaCommand(mainController, area.uid));
		});
    }

	public function removeRoom(question = true) {
		final item = mainController.tv_roomList.selectedItem;
		if (item == null)
			return;
		final room = mainModel.getRoomByUID(mainController.tv_roomList.selectedItem.uid);
		if (room == null)
			return;
		if (!question) {
			commandManager.addCommand(new RemoveRoomCommand(mainController));
			return;
		}
		mainController.openQuestion("確定刪除所選場所嗎？", "歸屬於該場所的所有設備和點位會一并刪除，確定刪除所選場所嗎？", () -> {
			commandManager.addCommand(new RemoveRoomCommand(mainController));
		});
	}

	public function removeEquipment(question = true) {
		final e = mainController.tv_equipmentList.selectedItem;
		if (e == null)
			return;
		if (!question) {
			commandManager.addCommand(new RemoveEquipmentCommand(mainController));
			return;
		}
		mainController.openQuestion("確定刪除所選設備嗎？", "歸屬於該設備和點位會一并刪除，確定刪除所選設備嗎？", () -> {
			commandManager.addCommand(new RemoveEquipmentCommand(mainController));
		});
	}

	public function removePoint(question = true) {
		if (mainController.tv_pointList.selectedItem == null)
			return;
		if (!question) {
			commandManager.addCommand(new RemovePointCommand(mainController));
			return;
		}
		mainController.openQuestion("確定刪除所選點位嗎？", "確定刪除所選點位嗎？", () -> {
			commandManager.addCommand(new RemovePointCommand(mainController));
		});
	}

    public function addArea() {
        commandManager.addCommand(new AddAreaCommand(mainController));
    }

    public function removeLayer(question = true){
        final item = mainController.tv_layerList.selectedItem;
		if (item == null)
			return;
		final layer = mainModel.getLayerByUID(item.uid);
        if(!question){
            commandManager.addCommand(new RemoveLayerCommand(mainController, layer));
            return;
        }
		mainController.openQuestion("確定刪除所選標簽嗎？", "確定刪除所選標簽嗎？", () -> {
			commandManager.addCommand(new RemoveLayerCommand(mainController, layer));
		});
    }

    public function clearAll(){
        mainModel.clearAll();
    }

    public function save(){
        mainController.saveFile(mainController.getJson());
    }

    public function openFile(){
        mainController.openDialogAndSelectFile(function(obj) {
			mainController.openFromObj(obj);
		});
    }

    public function importFile(){
        mainController.openDialogAndSelectFile(function(obj) {
			mainController.importSystemFromObj(obj);
		});
    }

    public function moveDown(){
        final moveDistance = mainController.isShiftDown ? 5 : 1;
		if (mainModel.isRoomPage()) {
			commandManager.addCommand(new MoveRoomCommand(mainController, 2, moveDistance));
		}
		if (mainModel.isEquipmentPage()) {
			commandManager.addCommand(new MoveEquipmentCommand(mainController, 2, moveDistance));
		}
		if (mainModel.isPointPage()) {
			commandManager.addCommand(new MovePointCommand(mainController, 2, moveDistance));
		}
    }

    public function moveUp() {
		final moveDistance = mainController.isShiftDown ? 5 : 1;
		if (mainModel.isRoomPage()) {
			commandManager.addCommand(new MoveRoomCommand(mainController, 0, moveDistance));
		}
		if (mainModel.isEquipmentPage()) {
			commandManager.addCommand(new MoveEquipmentCommand(mainController, 0, moveDistance));
		}
		if (mainModel.isPointPage()) {
			commandManager.addCommand(new MovePointCommand(mainController, 0, moveDistance));
		}
	}

    public function moveLeft() {
		final moveDistance = mainController.isShiftDown ? 5 : 1;
		if (mainModel.isRoomPage()) {
			commandManager.addCommand(new MoveRoomCommand(mainController, 3, moveDistance));
		}
		if (mainModel.isEquipmentPage()) {
			commandManager.addCommand(new MoveEquipmentCommand(mainController, 3, moveDistance));
		}
		if (mainModel.isPointPage()) {
			commandManager.addCommand(new MovePointCommand(mainController, 3, moveDistance));
		}
	}

	public function moveRight() {
		final moveDistance = mainController.isShiftDown ? 5 : 1;
		if (mainModel.isRoomPage()) {
			commandManager.addCommand(new MoveRoomCommand(mainController, 1, moveDistance));
		}
		if (mainModel.isEquipmentPage()) {
			commandManager.addCommand(new MoveEquipmentCommand(mainController, 1, moveDistance));
		}
		if (mainModel.isPointPage()) {
			commandManager.addCommand(new MovePointCommand(mainController, 1, moveDistance));
		}
	}

    public function undo(){
        commandManager.undo();
    }

    public function redo(){
        commandManager.redo();
    }
}
