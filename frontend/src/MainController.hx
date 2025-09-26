package;

import components.HotkeyComponent;
import haxe.ui.parsers.ui.ComponentStyleInfo;
import js.html.MessageEvent;
import js.html.Worker;
import js.html.CustomEvent;
import js.html.Event;
import utils.Server;
import views.FileListView;
import js.html.FormData;
import utils.imageStrategy.PNGStrategy;
import utils.imageStrategy.PDFStrategy;
import interfaces.AImageStrategy;
import js.html.Element;
import utils.Tool;
import utils.imageStrategy.SVGStrategy;
import js.lib.Promise;
import js.html.BodyElement;
import js.html.CanvasElement;
import js.html.Document;
import js.html.XMLHttpRequest;
import haxe.Log;
import haxe.ui.notifications.NotificationManager;
import commands.BatchEditRoomCommand;
import haxe.ui.containers.Box;
import commands.AlignPointCommand;
import commands.AlignRoomCommand;
import commands.MovePointCommand;
import commands.MoveEquipmentCommand;
import commands.MoveRoomCommand;
import haxe.ui.containers.dialogs.Dialog.DialogButton;
import haxe.ui.containers.dialogs.Dialogs;
import commands.RemovePointCommand;
import commands.BatchEditEquipmentCommand;
import commands.BatchEditPointCommand;
import commands.RemoveRoomCommand;
import views.EditPointView;
import Define.Point;
import views.EditRoomView;
import views.EditLayerView;
import views.EditEquipmentView;
import views.EquipmentView;
import views.EditAreaView;
import views.PointView;
import views.RoomView;
import commands.ClearSelectPointCommand;
import commands.ClearSelectEquipmentCommand;
import commands.ClearSelectRoomCommand;
import commands.SelectPointCommand;
import commands.AddPointCommand;
import unitTest.TestAll;
import commands.AddRoomCommand;
import haxe.ui.containers.TableView;
import commands.SelectRoomCommand;
import Define.Room;
import format.csv.Data.Record;
import format.csv.Reader;
import commands.AlignEquipmentCommand;
import commands.ChangeEditModeCommand;
import commands.ChangeShowNoLayerCommand;
import commands.ChangeLayerVisibleCommand;
import commands.RemoveLayerCommand;
import haxe.Timer;
import Define.Equipment;
import commands.RemoveEquipmentCommand;
import commands.SelectEquipmentCommand;
import commands.AddEquipmentCommand;
import commands.SelectLayerCommand;
import Define.Layer;
import commands.AddLayerCommand;
import commands.SelectAreaCommand;
import commands.EditAreaCommand;
import commands.RemoveAreaCommand;
import commands.AddAreaCommand;
import js.html.svg.SVGElement;
import commands.CommandManager;
import Define.Area;
import haxe.ui.events.UIEvent;
import haxe.ui.events.KeyboardEvent;
import haxe.Json;
import js.html.Blob;
import js.Syntax;
import js.html.FileReader;
import js.Browser;
import js.html.InputElement;
import js.html.ImageElement;
import haxe.ui.containers.VBox;
import haxe.ui.events.MouseEvent;
import utils.BoxSelection;
import utils.Pool;
import components.CanvasScaleMoveComponent;

@:build(haxe.ui.ComponentBuilder.build("assets/main-view.xml"))
class MainController extends VBox {
	public var canvasScaleMoveCompo:CanvasScaleMoveComponent;
	public var hotkeyCompo:HotkeyComponent;

	public var roomViews:Array<RoomView> = [];
	public var equipmentViews:Array<EquipmentView> = [];
	public var pointViews:Array<PointView> = [];

	public var isShiftDown = false;

	private final systemLogMaxCount = 100;
	private final systemLogs:Array<String> = [];

	private var errorLogs:Array<String> = [];

	private final mainModel = MainModel.getInstance();
	private final commandManager = CommandManager.getInstance();

	final boxSelectionView = new BoxSelection();

	final equipmentViewPool = new Pool<EquipmentView>();
	final roomViewPool = new Pool<RoomView>();
	final pointViewPool = new Pool<PointView>();

	var imageStrategy:AImageStrategy;
	var svgStrategy:AImageStrategy;
	var pdfStrategy:AImageStrategy;
	var pngStrategy:AImageStrategy;

	public function new() {
		super();

		// 測試多線程
		// final w = new Worker("worker.js");
		// w.postMessage({ iterations: 100000 });
		// w.onmessage = function(event:MessageEvent) {
		// 	trace("計算結果: " + event.data);
		// };

		// 關閉網頁預設右鍵功能
		Browser.window.document.addEventListener('contextmenu', function(e) {
			e.preventDefault();
		});

		// new CanvasScaleMoveComponent(); new ScaleMoveComponents();

		final modelInstEvt = MainModel.getInstance().evt;
		modelInstEvt.addEventListener(MainModel.ON_AREA_ADD, onAreaAdd);
		modelInstEvt.addEventListener(MainModel.ON_AREA_REMOVE, onAreaRemove);
		modelInstEvt.addEventListener(MainModel.ON_AREA_EDIT, onAreaEdit);
		modelInstEvt.addEventListener(MainModel.ON_LAYER_ADD, onLayerAdd);
		modelInstEvt.addEventListener(MainModel.ON_LAYER_REMOVE, onLayerRemove);
		modelInstEvt.addEventListener(MainModel.ON_LAYER_EDIT, onLayerEdit);
		modelInstEvt.addEventListener(MainModel.ON_ROOM_ADD, onRoomAdd);
		modelInstEvt.addEventListener(MainModel.ON_ROOM_REMOVE, onRoomRemove);
		modelInstEvt.addEventListener(MainModel.ON_ROOM_EDIT, onRoomEdit);
		modelInstEvt.addEventListener(MainModel.ON_EQUIPMENT_ADD, onEquipmentAdd);
		modelInstEvt.addEventListener(MainModel.ON_EQUIPMENT_REMOVE, onEquipmentRemove);
		modelInstEvt.addEventListener(MainModel.ON_EQUIPMENT_CLEAR, onEquipmentClear);
		modelInstEvt.addEventListener(MainModel.ON_EQUIPMENT_EDIT, onEquipmentEdit);
		modelInstEvt.addEventListener(MainModel.ON_POINT_ADD, onPointAdd);
		modelInstEvt.addEventListener(MainModel.ON_POINT_REMOVE, onPointRemove);
		modelInstEvt.addEventListener(MainModel.ON_POINT_EDIT, onPointEdit);
		modelInstEvt.addEventListener(MainModel.ON_SHOW_LAYER_CHANGE, onShowLayerChange);
		modelInstEvt.addEventListener(MainModel.ON_CLEAR, onClear);
		modelInstEvt.addEventListener(MainModel.ON_LAST_SELECT_AREA_CHANGE, onLastSelectAreaChange);
		modelInstEvt.addEventListener(MainModel.ON_LAST_SELECT_POINT_CHANGE, onLastSelectPointChange);
		modelInstEvt.addEventListener(MainModel.ON_LAST_SELECT_EQUIPMENT_CHANGE, onLastSelectEquipmentChange);
		modelInstEvt.addEventListener(MainModel.ON_LAST_SELECT_ROOM_CHANGE, onLastSelectRoomChange);

		final serverInstEvt = Server.getInstance().evt;
		serverInstEvt.addEventListener(Server.ON_REQUEST_START, onRequestStart);
		serverInstEvt.addEventListener(Server.ON_REQUEST_SUCCESS, onRequestSuccess);
		serverInstEvt.addEventListener(Server.ON_REQUEST_FAILED, onRequestFailed);
		serverInstEvt.addEventListener(Server.ON_REQUEST_CONNECT_FAILED, onRequestFailed);

		svgStrategy = new SVGStrategy(this);
		pdfStrategy = new PDFStrategy(this);
		pngStrategy = new PNGStrategy(this);

		Browser.window.document.addEventListener('keydown', onKeyDown);
		Browser.window.document.addEventListener('keyup', onKeyUp);

		canvasScaleMoveCompo = new CanvasScaleMoveComponent(box_equipmentContainer, box_imageContainer);
		canvasScaleMoveCompo.evt.addEventListener(MouseEvent.MOUSE_DOWN, onBoxPointerContainerMouseDown);
		canvasScaleMoveCompo.evt.addEventListener(MouseEvent.MOUSE_UP, onBoxPointerContainerMouseUp);
		canvasScaleMoveCompo.evt.addEventListener(CanvasScaleMoveComponent.ON_IMAGE_TRANSFORM, onImageTransform);
		canvasScaleMoveCompo.evt.addEventListener(CanvasScaleMoveComponent.ON_SELECTION_BORDER_RESIZE, onSelectionBorderResize);

		hotkeyCompo = new HotkeyComponent(this);

		// tab_main.onChange = onTabMainChange;

		tv_areaList.onClick = onAreaListClick;

		// tv_areaList.onDblClick = onAreaListDdClick;

		tv_roomList.hide();
		tv_roomList.onClick = onRoomListClick;
		// tv_roomList.onDblClick = onRoomListDblClick;

		tv_layerList.onClick = onLayerListClick;

		// 雙擊事件容易誤操作，先關閉
		// tv_layerList.onDblClick = onLayerListDblClick;

		tv_equipmentList.onClick = onEquipmentListClick;
		tv_equipmentList.onDblClick = onEquipmentListDblClick;

		tv_pointList.onClick = onPointListClick;
		tv_pointList.onDblClick = onPointListDblClick;

		// btn_addArea.onClick = onBtnAddAreaClick;
		// btn_editArea.onClick = onBtnEditAreaClick;
		// btn_removeArea.onClick = onBtnRemoveAreaClick;

		// btn_removeRoom.onClick = onBtnRemoveRoomClick;
		// btn_clearSelectRoom.onClick = onBtnClearSelectRoomClick;

		// btn_addLayer.onClick = onBtnAddLayerClick;
		// btn_editLayer.onClick = onBtnEditLayerClick;
		// btn_removeLayer.onClick = onBtnRemoveLayerClick;
		// btn_selectAllLayer.onClick = onBtnSelectAllLayerClick;
		// btn_clearAllLayer.onClick = onBtnClearAllLayerClick;

		// btn_editEquipment.onClick = onBtnEditEquipmentClick;
		// btn_showNoLayer.onClick = onBtnShowNoLayerClick;
		// btn_selectChildren.onClick = onBtnSelectChildrenClick;
		// btn_horiSeperate.onClick = onBtnHoriSeperateClick;
		// btn_vertSeperate.onClick = onBtnVertSeperateClick;

		// opt_equipmentMode.onClick = onOptEquipmentModeClick;
		// opt_roomMode.onClick = onOptRoomModeClick;
		// opt_pointMode.onClick = onOptPointModeClick;

		chk_filter.onClick = onChkFilterClick;
		chk_room.onChange = onChkRoomChange;
		chk_log.onChange = onChkChange;

		// btn_vertAlign.onClick = onBtnVertAlignClick;
		// btn_horiAlign.onClick = onBtnHoriAlignClick;

		

		// btn_moveUp.onClick = onBtnMoveUpClick;
		// btn_moveDown.onClick = onBtnMoveDownClick;
		// btn_moveLeft.onClick = onBtnMoveLeftClick;
		// btn_moveRight.onClick = onBtnMoveRightClick;
		// btn_duplicate.onClick = onBtnDuplicateClick;
		// btn_remove.onClick = onBtnRemoveClick;
		// btn_batchEdit.onClick = onBtnBatchEditClick;
		// btn_clearSelect.onClick = onBtnClearSelectionClick;

		// btn_undo.onClick = onBtnUndoClick;
		// btn_redo.onClick = onBtnRedoClick;

		// btn_open.onClick = onBtnOpenClick;
		// btn_import.onClick = onBtnImportClick;
		// btn_importCSV.onClick = onBtnImportCSVClick;
		// btn_save.onClick = onBtnSaveClick;
		// btn_clear.onClick = onBtnNewFileClick;
		// btn_openCloud.onClick = onBtnOpenCloudClick;
		// btn_clearLog.onClick = onBtnClearLogClick;
		// btn_runTest.onClick = function(e) {
		// 	TestAll.main(this);
		// }

		// btn_updateEquipments.onClick = function(e) {
		// 	resetEquipmentPointViews();
		// }

		

		// btn_clearEquipments.onClick = function(e) {
		// 	mainModel.clearAllEquipments();
		// }

		// 開了這個之後會導致切換區域后，平面圖無法被控制
		// 這裏的change都有風險，不論是程式修改的參數還是手動修改，都會觸發，很難控制流程
		// pg_area.onChange = onPgAreaChange;

		// 這裏的change都有風險，不論是程式修改的參數還是手動修改，都會觸發，很難控制流程
		// pg_room.onChange = onPgRoomChange;

		// 這裏的change都有風險，不論是程式修改的參數還是手動修改，都會觸發，很難控制流程
		// pg_equipment.onChange = onPgEquipmentChange;

		// 因爲以上原因，先把屬性欄位關閉
		// box_props.hide();

		

		

		// hideAllProps();

		tab_logs.hide();

		

		mainModel.clearAll();

		appendSystemLog("歡迎使用設備點位編輯器!");

		// slr_posX.onChange = function(e) {
		// 	imgTransformParams[0] = e.value * .01 * 1000;
		// 	imageTransformUpdate();
		// }

		// slr_posY.onChange = function(e) {
		// 	imgTransformParams[1] = e.value * .01 * 1000;
		// 	imageTransformUpdate();
		// }

		// slr_scale.onChange = function(e) {
		// 	// 0~100 => 0~1
		// 	final scaleValue = e.value * .01;

		// 	// 0~1 => 0~1.5
		// 	scaleValue *= 1.5;

		// 	// 0~1.5 => 0.5~2.0
		// 	scaleValue += 0.5;

		// 	imgTransformParams[2] = scaleValue;
		// 	imageTransformUpdate();
		// }

		// Server.getInstance().getFileList().handle(function(out) {
		// 	trace(out);
		// });
		// test();

		// var xhr = new XMLHttpRequest();
		// xhr.withCredentials = true;

		// xhr.addEventListener("readystatechange", function() {
		// 	if (xhr.readyState == 4) {
		// 		trace(xhr.responseText);
		// 	}
		// 	trace(xhr.readyState);
		// });
		// xhr.open("GET", "http://192.168.0.122:9090/api/json-data/names");
		// xhr.send();

		// 获取PDF文件的URL

		Syntax.code("pdfjsLib").GlobalWorkerOptions.workerSrc = "https://cdnjs.cloudflare.com/ajax/libs/pdf.js/4.7.76/pdf.worker.mjs";
	}

	public function openQuestion(title, msg, cbYes) {
		Dialogs.messageBox(msg, title, "question", true, (btn) -> {
			if (btn == DialogButton.YES) {
				cbYes();
			}
		});
	}

	function openNotification(title, msg) {
		NotificationManager.instance.addNotification({
			title: title,
			body: msg
		});
	}

	function onTabMainChange(e) {
		// mainModel.currentPage = tab_main.selectedPage.text;
	}

	public function onAreaListClick(e) {
		if (tv_areaList.selectedItem == null)
			return;
		commandManager.addCommand(new SelectAreaCommand(this));
	}

	// function onAreaListDdClick(e) {
	// 	openEditAreaView();
	// }

	public function onRoomListClick(e) {
		if (tv_roomList.selectedItem == null)
			return;
		final uid = tv_roomList.selectedItem.uid;

		final selects:Map<String, Room> = [];
		final room = mainModel.getRoomByUID(uid);
		selects.set(room.uid, room);

		commandManager.addCommand(new SelectRoomCommand(this, selects, isShiftDown));
		commandManager.addCommand(new ChangeEditModeCommand(this, 0));
	}

	function onRoomListDblClick(e) {
		if (tv_roomList.selectedItem == null)
			return;
		final room = mainModel.getRoomByUID(tv_roomList.selectedItem.uid);
		final selects:Map<String, Room> = [];
		selects.set(room.uid, room);
		openEditRoomView(selects);
	}

	function onLayerListClick(e) {
		// 點選list中的checkbox， 觸發點擊事件的時候，資料端的checkbox資料不是最新的，delay之後才會可以獲取最新的，這裏先取得舊資料
		// 先取得visible修改前的資料
		final oldLayers = tv_layerList.dataSource.clone();

		// dataSource的clone好像不是真的clone，所以無法真的拿來用，所以自己建立一個副本
		final oldVisibles = [];
		for (i in 0...oldLayers.size) {
			oldVisibles.push(oldLayers.get(i).visible);
		}

		// 這裏delay一下，取得最新的來比對是否切換visible
		Timer.delay(function() {
			// 檢查是否這次的點擊是切換visible
			var isVisibleChange = false;
			final newLayers = tv_layerList.dataSource.clone();
			for (i in 0...oldLayers.size) {
				final newLayer = newLayers.get(i);
				final oldVisible = oldVisibles[i];

				if (oldVisible != newLayer.visible) {
					isVisibleChange = true;
					break;
				}
			}

			// 是否點擊visible分別走不同的command
			if (isVisibleChange) {
				commandManager.addCommand(new ChangeLayerVisibleCommand(this));
			} else {
				// 只是點擊layer不需要可以回溯
				// commandManager.addCommand(new SelectLayerCommand(this));
			}
		}, 20);
	}

	function onLayerListDblClick(e) {
		openEditLayerView();
	}

	public function onEquipmentListClick(e) {
		if (tv_equipmentList.selectedItem == null)
			return;

		final selects:Map<String, Equipment> = [];
		final e = mainModel.getEquipmentByUID(tv_equipmentList.selectedItem.uid);
		selects.set(e.uid, e);

		commandManager.addCommand(new ClearSelectPointCommand(this));
		commandManager.addCommand(new SelectEquipmentCommand(this, selects, isShiftDown));
		commandManager.addCommand(new ChangeEditModeCommand(this, 1));
	}

	function onEquipmentListDblClick(e) {
		final item = tv_equipmentList.selectedItem;
		if (item == null)
			return;

		final model = mainModel.getEquipmentByUID(item.uid);
		if (model == null)
			return;

		final models = new Map<String, Equipment>();
		models.set(model.uid, model);

		openEditEquipmentView(models);
	}

	public function onPointListClick(e) {
		if (tv_pointList.selectedItem == null)
			return;

		final selects:Map<String, Point> = [];
		final p = mainModel.getPointByUID(tv_pointList.selectedItem.uid);
		selects.set(p.uid, p);

		commandManager.addCommand(new SelectPointCommand(this, selects, isShiftDown));
		commandManager.addCommand(new ChangeEditModeCommand(this, 2));
	}

	function onPointListDblClick(e:UIEvent) {
		if (tv_pointList.selectedItem == null)
			return;
		final point = mainModel.getPointByUID(tv_pointList.selectedItem.uid);
		final models = new Map<String, Point>();
		models.set(point.uid, point);
		openEditPointView(models);
	}

	function updateAreaAndReset() {
		updateAreaList();
		resetRoomViews();
		resetEquipmentPointViews();
	}

	function updateAreaView(area:Area) {
		clearImageContainer();

		function callback() {
			imageTransformUpdate();
			updateAreaList();
			updateEquipmentList();
			updatePointList();
			updateRoomList();
		}

		displayImage(area).finally(callback).catchError((msg) -> {
			appendErrorLog(msg);
		});
	}

	function changeRoomView() {
		// resetEquipmentPointViews();
		resetRoomViews();
		resetEquipmentPointViews();
	}

	// function onModelLayerChange() {
	// 	updateLayerList();
	// }
	// function onModelShowNoLayerChange(e) {
	// 	resetEquipmentPointViews();
	// }
	// function onModelLastSelectedLayerChange(e) {
	// 	Tool.selectListByUID(tv_layerList, mainModel.lastSelectedLayerUID);
	// }

	function changeAreaView() {
		Tool.selectListByUID(tv_areaList, mainModel.lastSelectedAreaUID);

		var item = tv_areaList.selectedItem;
		if (item == null) {
			return;
		}

		// 這個方法會呼叫到updateEquipmentList，有了新的設備列表就可以做選擇的還原
		displayArea(item.uid);
	}

	// function onModelLastSelectedPointChange(e) {
	// 	Tool.selectListByUID(tv_pointList, mainModel.lastSelectedPointUID);
	// }
	// function onModelLastSelectedEquipmentChange(e) {
	// 	Tool.selectListByUID(tv_equipmentList, mainModel.lastSelectedEquipmentUID);
	// }
	// function onModelLastSelectedRoomChange(e) {
	// 	Tool.selectListByUID(tv_roomList, mainModel.lastSelectedRoomUID);
	// }
	// function onModelEditModeChange(e) {
	// 	resetEquipmentPointViews();
	// }
	// function onModelLastSelectedEquipmentIdChange(e) {
	// 	updateEquipmentViewColor();
	// }
	// function onModelEquipmentAdd(e:UIEvent) {
	// 	resetEquipmentPointViews();
	// }

	function onModelEquipmentEdit(e:UIEvent) {
		// final editModel = e.data;
		// if (editModel != null) {
		// 	showEquipmentProps(editModel);
		// }

		resetEquipmentPointViews();

		// 這個目前有效能問題，先關閉
		// updateLayerList();
	}

	function onModelClearEquipments(e:UIEvent) {
		resetEquipmentPointViews();
	}

	function onModelPointAdd(e) {
		resetEquipmentPointViews();
	}

	// function onModelPointEdit(e:UIEvent) {
	// 	// final editModel = e.data;
	// 	// if (editModel != null) {
	// 	// 	showEquipmentProps(editModel);
	// 	// }
	// 	resetEquipmentPointViews();
	// 	updateLayerList();
	// }
	// function onModelClearAll(e:UIEvent) {
	// 	clearAllView();
	// }

	// public function onBtnAddAreaClick(e) {
	// 	commandManager.addCommand(new AddAreaCommand(this));
	// }

	// function onBtnEditAreaClick(e) {
	// 	openEditAreaView();
	// }

	public function onEditAreaBtnConfirmClick(e:UIEvent) {
		final editArea = e.data;
		final oldArea = mainModel.getAreaByUID(editArea.uid);
		commandManager.addCommand(new EditAreaCommand(this, editArea, oldArea));

		updateErrorLog();
	}

	// public function onBtnRemoveAreaClick(e:MouseEvent) {
	// 	final area = tv_areaList.selectedItem;
	// 	if (area == null)
	// 		return;
	// 	openQuestion("確定刪除所選區域嗎？", "確定刪除所選區域嗎？", () -> {
	// 		removeArea(area.uid);
	// 	});
	// }

	// public function onBtnRemoveRoomClick(e) {
	// 	final item = tv_roomList.selectedItem;
	// 	if (item == null)
	// 		return;
	// 	final room = mainModel.getRoomByUID(tv_roomList.selectedItem.uid);
	// 	if (room == null)
	// 		return;

	// 	openQuestion("確定刪除所選場所嗎？", "歸屬於該場所的所有設備和點位會一并刪除，確定刪除所選場所嗎？", () -> {
	// 		removeRoom();
	// 	});
	// }

	function onBtnClearSelectRoomClick(e) {
		commandManager.addCommand(new ClearSelectRoomCommand(this));

		// showRoomProps(null);
	}

	// function onBtnAddLayerClick(e) {
	// 	commandManager.addCommand(new AddLayerCommand(this));
	// }

	// function onBtnEditLayerClick(e) {
	// 	openEditLayerView();
	// }

	function onEditLayerBtnConfirmClick(e:UIEvent) {
		final editLayer = e.data;
		mainModel.editLayer(editLayer);
	}

	// function onBtnRemoveLayerClick(e) {
	// 	final item = tv_layerList.selectedItem;
	// 	if (item == null)
	// 		return;
	// 	final layer = mainModel.getLayerByUID(item.uid);
	// 	openQuestion("確定刪除所選標簽嗎？", "確定刪除所選標簽嗎？", () -> {
	// 		commandManager.addCommand(new RemoveLayerCommand(this, layer));
	// 	});
	// }

	// function onBtnSelectAllLayerClick(e) {
	// 	commandManager.addCommand(new ChangeLayerVisibleCommand(this, 1));
	// }

	// function onBtnClearAllLayerClick(e) {
	// 	commandManager.addCommand(new ChangeLayerVisibleCommand(this, 2));
	// }

	// public function onBtnRemoveEquipmentClick(e) {
	// 	final e = tv_equipmentList.selectedItem;
	// 	if (e == null)
	// 		return;
	// 	openQuestion("確定刪除所選設備嗎？", "歸屬於該設備和點位會一并刪除，確定刪除所選設備嗎？", () -> {
	// 		removeEquipment();
	// 	});
	// }

	function onBtnBatchEditRoomClick(e) {
		final model:Map<String, Room> = [];
		for (key => value in mainModel.getRooms()) {
			if (value.focus) {
				model.set(key, value);
			}
		}
		if (Tool.getMapLength(model) == 0) {
			return;
		}
		openEditRoomView(model);
	}

	function onBtnBatchEditEquipmentClick(e) {
		final model:Map<String, Equipment> = [];
		for (key => value in mainModel.getEquipments()) {
			if (value.focus) {
				model.set(key, value);
			}
		}
		if (Tool.getMapLength(model) == 0) {
			return;
		}
		openEditEquipmentView(model);
	}

	function onBtnClearSelectEquipmentClick(e) {
		commandManager.addCommand(new ClearSelectEquipmentCommand(this));
	}

	// function onBtnRemovePointClick(e) {
	// 	if (tv_pointList.selectedItem == null)
	// 		return;
	// 	openQuestion("確定刪除所選點位嗎？", "確定刪除所選點位嗎？", () -> {
	// 		removePoint();
	// 	});
	// }

	function onBtnBatchEditPointClick(e) {
		final models:Map<String, Point> = [];
		final points = mainModel.getPoints();
		for (key => value in points) {
			if (value.focus) {
				models.set(key, value);
			}
		}
		if (Tool.getMapLength(models) == 0)
			return;

		openEditPointView(models);
	}

	function onBtnClearSelectClick(e) {
		commandManager.addCommand(new ClearSelectPointCommand(this));
	}

	// function onBtnEditModeClick(e) {
	// 	commandManager.addCommand(new ChangeEditModeCommand(this));
	// }

	// function onBtnEditEquipmentClick(e) {
	// 	final item = tv_equipmentList.selectedItem;
	// 	if (item == null)
	// 		return;

	// 	final model = mainModel.getEquipmentByUID(item.uid);
	// 	if (model == null)
	// 		return;

	// 	final models = new Map<String, Equipment>();
	// 	models.set(model.uid, model);

	// 	openEditEquipmentView(models);
	// }

	// function onBtnShowNoLayerClick(e:UIEvent) {
	// 	commandManager.addCommand(new ChangeShowNoLayerCommand(this));
	// }

	function onBtnVertAlignClick(e) {
		if (mainModel.isEquipmentPage()) {
			commandManager.addCommand(new AlignEquipmentCommand(this, false, false));
		}
		if (mainModel.isRoomPage()) {
			commandManager.addCommand(new AlignRoomCommand(this, false, false));
		}
		if (mainModel.isPointPage()) {
			commandManager.addCommand(new AlignPointCommand(this, false, false));
		}
	}

	function onBtnHoriAlignClick(e) {
		if (mainModel.isEquipmentPage()) {
			commandManager.addCommand(new AlignEquipmentCommand(this, true, false));
		}
		if (mainModel.isRoomPage()) {
			commandManager.addCommand(new AlignRoomCommand(this, true, false));
		}
		if (mainModel.isPointPage()) {
			commandManager.addCommand(new AlignPointCommand(this, true, false));
		}
	}

	// function onBtnSelectChildrenClick(e) {
	// 	// 先處理設備，因爲有先後問題
	// 	if (mainModel.isEquipmentPage()) {
	// 		final selects:Map<String, Point> = [];
	// 		for (index => value in equipmentViews) {
	// 			if (value.model.focus) {
	// 				final equipment = mainModel.getEquipmentByUID(value.model.uid);
	// 				if (equipment == null)
	// 					return;

	// 				for (index => pointUID in equipment.points) {
	// 					final point = mainModel.getPointByUID(pointUID);
	// 					if (!point.followEquipment) {
	// 						selects.set(point.uid, point);
	// 					}
	// 				}
	// 			}
	// 		}

	// 		commandManager.addCommand(new ChangeEditModeCommand(this, 2));
	// 		commandManager.addCommand(new SelectPointCommand(this, selects, isShiftDown));
	// 	}

	// 	// 再處理場所
	// 	if (mainModel.isRoomPage()) {
	// 		final selects:Map<String, Equipment> = [];
	// 		for (index => value in roomViews) {
	// 			if (value.model.focus) {
	// 				final room = mainModel.getRoomByUID(value.model.uid);
	// 				if (room == null)
	// 					return;

	// 				for (index => equipmentUID in room.equipments) {
	// 					final equipment = mainModel.getEquipmentByUID(equipmentUID);
	// 					selects.set(equipment.uid, equipment);
	// 				}
	// 			}
	// 		}

	// 		commandManager.addCommand(new ChangeEditModeCommand(this, 1));
	// 		commandManager.addCommand(new SelectEquipmentCommand(this, selects, isShiftDown));
	// 	}
	// }

	// function onBtnHoriSeperateClick(e) {
	// 	if (mainModel.isEquipmentPage()) {
	// 		commandManager.addCommand(new AlignEquipmentCommand(this, true, true));
	// 	}
	// 	if (mainModel.isPointPage()) {
	// 		commandManager.addCommand(new AlignPointCommand(this, true, true));
	// 	}
	// }

	// function onBtnVertSeperateClick(e) {
	// 	if (mainModel.isEquipmentPage()) {
	// 		commandManager.addCommand(new AlignEquipmentCommand(this, false, true));
	// 	}
	// 	if (mainModel.isPointPage()) {
	// 		commandManager.addCommand(new AlignPointCommand(this, false, true));
	// 	}
	// }

	// public function onBtnMoveUpClick(e) {
	// 	final moveDistance = isShiftDown ? 5 : 1;
	// 	if (mainModel.isRoomPage()) {
	// 		commandManager.addCommand(new MoveRoomCommand(this, 0, moveDistance));
	// 	}
	// 	if (mainModel.isEquipmentPage()) {
	// 		commandManager.addCommand(new MoveEquipmentCommand(this, 0, moveDistance));
	// 	}
	// 	if (mainModel.isPointPage()) {
	// 		commandManager.addCommand(new MovePointCommand(this, 0, moveDistance));
	// 	}
	// }

	// public function onBtnMoveDownClick(e) {
	// 	final moveDistance = isShiftDown ? 5 : 1;
	// 	if (mainModel.isRoomPage()) {
	// 		commandManager.addCommand(new MoveRoomCommand(this, 2, moveDistance));
	// 	}
	// 	if (mainModel.isEquipmentPage()) {
	// 		commandManager.addCommand(new MoveEquipmentCommand(this, 2, moveDistance));
	// 	}
	// 	if (mainModel.isPointPage()) {
	// 		commandManager.addCommand(new MovePointCommand(this, 2, moveDistance));
	// 	}
	// }

	// public function onBtnMoveLeftClick(e) {
	// 	final moveDistance = isShiftDown ? 5 : 1;
	// 	if (mainModel.isRoomPage()) {
	// 		commandManager.addCommand(new MoveRoomCommand(this, 3, moveDistance));
	// 	}
	// 	if (mainModel.isEquipmentPage()) {
	// 		commandManager.addCommand(new MoveEquipmentCommand(this, 3, moveDistance));
	// 	}
	// 	if (mainModel.isPointPage()) {
	// 		commandManager.addCommand(new MovePointCommand(this, 3, moveDistance));
	// 	}
	// }

	// public function onBtnMoveRightClick(e) {
	// 	final moveDistance = isShiftDown ? 5 : 1;
	// 	if (mainModel.isRoomPage()) {
	// 		commandManager.addCommand(new MoveRoomCommand(this, 1, moveDistance));
	// 	}
	// 	if (mainModel.isEquipmentPage()) {
	// 		commandManager.addCommand(new MoveEquipmentCommand(this, 1, moveDistance));
	// 	}
	// 	if (mainModel.isPointPage()) {
	// 		commandManager.addCommand(new MovePointCommand(this, 1, moveDistance));
	// 	}
	// }

	// public function onBtnRemoveClick(e) {
	// 	if (mainModel.isRoomPage()) {
	// 		onBtnRemoveRoomClick(null);
	// 	}
	// 	if (mainModel.isEquipmentPage()) {
	// 		onBtnRemoveEquipmentClick(null);
	// 	}
	// 	if (mainModel.isPointPage()) {
	// 		onBtnRemovePointClick(null);
	// 	}
	// }

	public function onBtnBatchEditClick(e) {
		if (mainModel.isRoomPage()) {
			onBtnBatchEditRoomClick(null);
		}
		if (mainModel.isEquipmentPage()) {
			onBtnBatchEditEquipmentClick(null);
		}
		if (mainModel.isPointPage()) {
			onBtnBatchEditPointClick(null);
		}
	}

	public function onBtnClearSelectionClick(e) {
		if (mainModel.isRoomPage()) {
			commandManager.addCommand(new ClearSelectRoomCommand(this));
		}
		if (mainModel.isEquipmentPage()) {
			commandManager.addCommand(new ClearSelectEquipmentCommand(this));
		}
		if (mainModel.isPointPage()) {
			commandManager.addCommand(new ClearSelectPointCommand(this));
		}
	}

	public function onEditEquipmentConfirmClick(e:UIEvent) {
		final editEquipments = e.data[0];
		final batchMode = e.data[1];
		final addPoints = e.data[2];
		final removePoints = e.data[3];
		final editPoints = e.data[4];
		commandManager.addCommand(new BatchEditEquipmentCommand(this, editEquipments, batchMode, addPoints, removePoints, editPoints));
	}

	// public function onBtnUndoClick(e) {
	// 	commandManager.undo();
	// }

	// public function onBtnRedoClick(e) {
	// 	commandManager.redo();
	// }

	function onImageTransform(e:CustomEvent) {
		imageTransformUpdate();
	}

	function onSelectionBorderResize(e:CustomEvent) {
		final mousePos:{x:Int, y:Int} = e.detail;
		boxSelectionView.setMovePos(mousePos.x, mousePos.y);

		if (boxSelectionView.isSelectMode() && boxSelectionView.parentComponent == null) {
			box_equipmentContainer.addComponent(boxSelectionView);

			// 關閉所有room、equipment、point的互動
			for (index => value in roomViews) {
				Tool.setInteractive(value, false);
			}
			for (index => value in equipmentViews) {
				Tool.setInteractive(value, false);
			}
			for (index => value in pointViews) {
				Tool.setInteractive(value, false);
			}
		}
	}

	function onBoxPointerContainerMouseDown(e:CustomEvent) {
		final mousePos:{x:Int, y:Int} = e.detail;
		boxSelectionView.setDownPos(mousePos.x, mousePos.y);
	}

	public function onBoxPointerContainerMouseUp(e:CustomEvent) {
		// isMouseLeftDown = false;

		final mousePos:{x:Int, y:Int} = e.detail;

		if (boxSelectionView.parentComponent != null) {
			box_equipmentContainer.removeComponent(boxSelectionView, false);

			// 開啟所有room、equipment、point的互動
			for (index => value in roomViews) {
				Tool.setInteractive(value, true);
			}
			for (index => value in equipmentViews) {
				Tool.setInteractive(value, true);
			}
			for (index => value in pointViews) {
				Tool.setInteractive(value, true);
			}
		}

		if (boxSelectionView.isSelectMode()) {
			final rect = boxSelectionView.getRect();
			final startX = rect[0];
			final startY = rect[1];
			final endX = rect[2];
			final endY = rect[3];

			final startViewPos = viewPosToModelPos(startX, startY);
			final endViewPos = viewPosToModelPos(endX, endY);

			if (mainModel.isRoomPage()) {
				final selects:Map<String, Room> = [];
				for (index => value in roomViews) {
					if (value.model.x > startViewPos[0] && value.model.x < endViewPos[0] && value.model.y > startViewPos[1] && value.model.y < endViewPos[1]) {
						selects.set(value.model.uid, value.model);
					}
				}
				commandManager.addCommand(new SelectRoomCommand(this, selects, isShiftDown));
			}

			if (mainModel.isEquipmentPage()) {
				final selects:Map<String, Equipment> = [];
				for (index => value in equipmentViews) {
					if (value.model.x > startViewPos[0] && value.model.x < endViewPos[0] && value.model.y > startViewPos[1] && value.model.y < endViewPos[1]) {
						selects.set(value.model.uid, value.model);
					}
				}
				commandManager.addCommand(new SelectEquipmentCommand(this, selects, isShiftDown));
			}

			if (mainModel.isPointPage()) {
				final selects:Map<String, Point> = [];
				for (index => value in pointViews) {
					if (value.model.x > startViewPos[0] && value.model.x < endViewPos[0] && value.model.y > startViewPos[1] && value.model.y < endViewPos[1]) {
						selects.set(value.model.uid, value.model);
					}
				}
				commandManager.addCommand(new SelectPointCommand(this, selects, isShiftDown));
			}
		} else {
			final modelPos = viewPosToModelPos(mousePos.x, mousePos.y);

			final area = tv_areaList.selectedItem;
			if (area == null)
				return;

			final areaItem = tv_areaList.selectedItem;
			final roomItem = tv_roomList.selectedItem;
			final equipItem = tv_equipmentList.selectedItem;
			final pointItem = tv_pointList.selectedItem;

			if (mainModel.isRoomPage()) {
				if (roomItem == null) {
					// 沒有選擇room的情況下就是新增room模式

					if (areaItem != null) {
						final roomUID = mainModel.getUID();
						final room = mainModel.generateRoom(roomUID, "場所");
						room.areaUID = areaItem.uid;
						room.x = modelPos[0];
						room.y = modelPos[1];
						commandManager.addCommand(new AddRoomCommand(this, [room]));
					} else {
						openNotification("請先選擇區域", "");
					}
				} else {
					// 有選擇room的情況下就是調整位置模式
					final room = mainModel.getRoomByUID(roomItem.uid);
					final ox = modelPos[0] - room.x;
					final oy = modelPos[1] - room.y;

					final rooms = mainModel.getRooms();
					final edits:Map<String, Room> = [];
					for (key => value in rooms) {
						if (value.focus) {
							value.x += ox;
							value.y += oy;
							edits.set(key, value);
						}
					}
					if (Tool.getMapLength(edits) > 0) {
						commandManager.addCommand(new BatchEditRoomCommand(this, rooms));
					}
				}
			}
			if (mainModel.isEquipmentPage()) {
				if (equipItem == null) {
					final equipmentUID = mainModel.getUID();
					final equipment = mainModel.generateEquipment(equipmentUID, "設備");
					equipment.areaUID = areaItem.uid;
					equipment.x = modelPos[0];
					equipment.y = modelPos[1];
					// equipment.focus = true;

					if (roomItem != null) {
						equipment.roomUID = roomItem.uid;
					}

					commandManager.addCommand(new AddEquipmentCommand(this, [equipment]));
				} else {
					final equip = mainModel.getEquipmentByUID(equipItem.uid);
					final ox = modelPos[0] - equip.x;
					final oy = modelPos[1] - equip.y;

					final equipments = mainModel.getEquipments();
					final edits:Map<String, Equipment> = [];
					for (key => value in equipments) {
						if (value.focus) {
							value.x += ox;
							value.y += oy;
							edits.set(key, value);
						}
					}
					if (Tool.getMapLength(edits) > 0) {
						commandManager.addCommand(new BatchEditEquipmentCommand(this, edits, false, [], [], []));
					}
				}
			}

			if (mainModel.isPointPage()) {
				if (pointItem == null) {
					final pointUID = mainModel.getUID();
					final point = mainModel.generatePoint(pointUID, "點位");
					point.areaUID = areaItem.uid;
					point.equipmentUID = equipItem == null ? "" : equipItem.uid;
					point.x = modelPos[0];
					point.y = modelPos[1];
					// point.focus = true;
					commandManager.addCommand(new AddPointCommand(this, [point]));

					// if (equipItem != null) {
					// 	final pointUID = mainModel.getUID();
					// 	final point = mainModel.generatePoint(pointUID, "點位");
					// 	point.areaUID = areaItem.uid;
					// 	point.equipmentUID = equipItem.uid;
					// 	point.x = modelPos[0];
					// 	point.y = modelPos[1];
					// 	// point.focus = true;
					// 	commandManager.addCommand(new AddPointCommand(this, [point]));
					// } else {
					// 	openNotification("請先選擇設備", "");
					// }
				} else {
					final point = mainModel.getPointByUID(pointItem.uid);
					final ox = modelPos[0] - point.x;
					final oy = modelPos[1] - point.y;

					final points = mainModel.getPoints();
					final edits:Map<String, Point> = [];
					for (key => value in points) {
						if (value.focus) {
							value.x += ox;
							value.y += oy;
							edits.set(key, value);
						}
					}
					if (Tool.getMapLength(edits) > 0) {
						commandManager.addCommand(new BatchEditPointCommand(this, edits));
					}
				}
			}
		}
	}

	function onKeyDown(e:KeyboardEvent) {
		// switch (e.keyCode) {
		// 	case js.html.KeyboardEvent.DOM_VK_SPACE:
		// 		isSpaceDown = true;
		// }

		isShiftDown = e.shiftKey;
	}

	function onKeyUp(e:KeyboardEvent) {
		if (!mainModel.isHotkeyEnabled)
			return;

		switch (e.keyCode) {
			// case js.html.KeyboardEvent.DOM_VK_SPACE:
			// 	isSpaceDown = false;
			case js.html.KeyboardEvent.DOM_VK_Y:
				if (e.ctrlKey) {
					hotkeyCompo.redo();
					// onBtnRedoClick(null);
				}
			case js.html.KeyboardEvent.DOM_VK_Z:
				if (e.ctrlKey) {
					hotkeyCompo.undo();
					// onBtnUndoClick(null);
				}
			case js.html.KeyboardEvent.DOM_VK_F:
				commandManager.addCommand(new ClearSelectEquipmentCommand(this));
				commandManager.addCommand(new ChangeEditModeCommand(this, 0));
			case js.html.KeyboardEvent.DOM_VK_E:
				commandManager.addCommand(new ClearSelectPointCommand(this));
				commandManager.addCommand(new ChangeEditModeCommand(this, 1));
			case js.html.KeyboardEvent.DOM_VK_Q:
				commandManager.addCommand(new ChangeEditModeCommand(this, 2));
			case js.html.KeyboardEvent.DOM_VK_C:
				onBtnClearSelectionClick(null);
			case js.html.KeyboardEvent.DOM_VK_DELETE:
				hotkeyCompo.remove();
				// onBtnRemoveClick(null);
			case js.html.KeyboardEvent.DOM_VK_B:
				onBtnBatchEditClick(null);

			case js.html.KeyboardEvent.DOM_VK_W:
				// onBtnMoveUpClick(null);
				hotkeyCompo.moveUp();
			case js.html.KeyboardEvent.DOM_VK_A:
				hotkeyCompo.moveLeft();
				// onBtnMoveLeftClick(null);
			case js.html.KeyboardEvent.DOM_VK_S:
				if (e.altKey) {
					hotkeyCompo.save();
					// onBtnSaveClick(null);
				} else {
					hotkeyCompo.moveDown();
					// onBtnMoveDownClick(null);
				}
			case js.html.KeyboardEvent.DOM_VK_D:
				hotkeyCompo.moveRight();
				// onBtnMoveRightClick(null);
			case js.html.KeyboardEvent.DOM_VK_O:
				if (e.altKey) {
					hotkeyCompo.openFile();
					// onBtnOpenClick(null);
				}
			case js.html.KeyboardEvent.DOM_VK_N:
				if (e.altKey) {
					openQuestion("確定要開新檔案嗎？", "確定要開新檔案嗎？", () -> {
						// onBtnNewFileClick(null);
						hotkeyCompo.clearAll();
					});
				}
			case js.html.KeyboardEvent.DOM_VK_I:
				if (e.altKey) {
					hotkeyCompo.importFile();
					// onBtnImportClick(null);
				}

			case js.html.KeyboardEvent.DOM_VK_H:
				onBtnHoriAlignClick(null);
			case js.html.KeyboardEvent.DOM_VK_V:
				onBtnVertAlignClick(null);
		}

		isShiftDown = e.shiftKey;
	}

	// function onBtnImportClick(e) {
	// 	openDialogAndSelectFile(function(obj) {
	// 		importSystemFromObj(obj);
	// 	});
	// }

	// function onBtnImportCSVClick(e) {
	// 	openDialogAndSelectFile(function(obj) {
	// 		final csv:Array<Record> = Reader.parseCsv(obj);
	// 		importFromCSV(csv);
	// 	});
	// }

	// function onBtnSaveClick(e) {
	// 	saveFile(getJson());
	// }

	// function onBtnNewFileClick(e) {
	// 	mainModel.clearAll();
	// }

	// function onBtnOpenCloudClick(e) {
	// 	openFileListView();
	// }

	function onPgAreaChange(e) {
		if (tv_areaList.selectedItem == null)
			return;
		final area = mainModel.getAreaByUID(tv_areaList.selectedItem.uid);
		if (area == null)
			return;

		// area.name = pro_area_name.value;
		// area.floor = pro_area_floor.value;
		// commandManager.addCommand(new EditRoomCommand(this, room));
		mainModel.editArea(area);
	}

	function onPgRoomChange(e) {
		final item = tv_roomList.selectedItem;
		if (item == null)
			return;
		final uid = item.uid;
		final room = mainModel.getRoomByUID(uid);
		if (room == null)
			return;

		// room.name = pro_room_name.value;
		// room.x = pro_room_pos_x.value;
		// room.y = pro_room_pos_y.value;
		// commandManager.addCommand(new EditRoomCommand(this, room));
		mainModel.editRoom(room);
	}

	function onPgEquipmentChange(e) {
		final item = tv_equipmentList.selectedItem;
		if (item == null)
			return;
		final uid = item.uid;
		final equipment = mainModel.getEquipmentByUID(uid);
		if (equipment == null)
			return;

		// equipment.name = pro_equip_name.value;
		// equipment.followRoom = pro_equip_follow.value;
		// equipment.x = pro_equip_pos_x.value;
		// equipment.y = pro_equip_pos_y.value;
		// commandManager.addCommand(new EditRoomCommand(this, room));
		mainModel.editEquipment(equipment);
	}

	// public function onOptEquipmentModeClick(e) {
	// 	// 只有被選到時會被觸發onChange。真是奇怪

	// 	commandManager.addCommand(new ClearSelectPointCommand(this));
	// 	commandManager.addCommand(new ChangeEditModeCommand(this, 1));
	// }

	// public function onOptRoomModeClick(e) {
	// 	// 只有被選到時會被觸發onChange。真是奇怪
	// 	commandManager.addCommand(new ClearSelectEquipmentCommand(this));
	// 	commandManager.addCommand(new ChangeEditModeCommand(this, 0));
	// }

	// public function onOptPointModeClick(e) {
	// 	// 只有被選到時會被觸發onChange。真是奇怪
	// 	commandManager.addCommand(new ChangeEditModeCommand(this, 2));
	// }

	public function onChkFilterClick(e) {
		resetEquipmentPointViews();
		resetRoomViews();
	}

	// function onBtnClearLogClick(e) {
	// 	clearSystemLog();
	// }

	function onChkChange(e) {
		chk_log.value ? tab_logs.show() : tab_logs.hide();
	}

	function onChkRoomChange(e) {
		chk_room.value ? tv_roomList.show() : tv_roomList.hide();
	}

	// function onBtnImportFloorCSVClick(e) {
	// 	openDialogAndSelectFile(function(obj) {
	// 		final csv:Array<Record> = Reader.parseCsv(obj);
	// 		importFloorFromCSV(csv);
	// 	});
	// }
	// function onBtnImportEquipmentCSVClick(e) {
	// 	openDialogAndSelectFile(function(obj) {
	// 		final csv:Array<Record> = Reader.parseCsv(obj);
	// 		importEquipmentFromCSV(csv);
	// 	});
	// }

	// function onBtnOpenClick(e) {
	// 	openDialogAndSelectFile(function(obj) {
	// 		openFromObj(obj);
	// 	});
	// }

	public function openEditEquipmentView(models:Map<String, Equipment>) {
		final dialog = new EditEquipmentView(this);
		dialog.showDialog();
		dialog.registerEvent(EditEquipmentView.ON_CONFIRM_CLICK, onEditEquipmentConfirmClick);
		dialog.model = models;
	}

	// function onBatchEditEquipmentConfirmClick(e:UIEvent) {
	// 	final model = e.data;
	// 	commandManager.addCommand(new BatchEditEquipmentCommand(this, model));
	// }

	function onBatchEditPointConfirmClick(e:UIEvent) {
		final models = e.data;
		commandManager.addCommand(new BatchEditPointCommand(this, models));
	}

	function openEditPointView(model:Map<String, Point>) {
		final dialog = new EditPointView();
		dialog.showDialog();
		dialog.registerEvent(EditPointView.ON_CONFIRM_CLICK, onEditPointConfirmClick);
		dialog.model = model;
	}

	public function onEditPointConfirmClick(e:UIEvent) {
		final point = e.data;
		commandManager.addCommand(new BatchEditPointCommand(this, point));
	}

	public function openEditAreaView() {
		final areaItem = tv_areaList.selectedItem;
		if (areaItem == null) {
			return;
		}

		final editAreaDialog = new EditAreaView();
		editAreaDialog.showDialog();
		editAreaDialog.areaModel = mainModel.getAreaByUID(areaItem.uid);
		editAreaDialog.registerEvent(EditAreaView.ON_FILE_SELECT, onEditAreaBtnConfirmClick);
	}

	public function openEditLayerView() {
		final item = tv_layerList.selectedItem;
		if (item == null)
			return;

		final model = mainModel.getLayerByUID(item.uid);
		if (model == null)
			return;

		final dialog = new EditLayerView();
		dialog.show();
		dialog.model = model;
		dialog.registerEvent(EditLayerView.ON_CONFIRM_CLICK, onEditLayerBtnConfirmClick);
	}

	function openEditRoomView(room:Map<String, Room>) {
		final dialog = new EditRoomView();
		dialog.showDialog();
		dialog.model = room;
		dialog.registerEvent(EditRoomView.ON_CONFIRM_CLICK, onEditRoomViewBtnConfirmClick);
	}

	public function onEditRoomViewBtnConfirmClick(e:UIEvent) {
		final model = e.data;
		commandManager.addCommand(new BatchEditRoomCommand(this, model));
	}

	public function openFileListView() {
		Server.getInstance().getFileList().then((data) -> {
			final dialog = new FileListView(data);
			dialog.registerEvent(FileListView.EVENT_FILE_LIST_LOAD_CLICK, onFileListLoadClick);
			dialog.registerEvent(FileListView.EVENT_FILE_LIST_SAVE_CLICK, onFileListSaveClick);
			dialog.registerEvent(FileListView.EVENT_FILE_LIST_SAVE_NEW_CLICK, onFileListSaveNewClick);
			dialog.showDialog();
		}).catchError((err) -> {
			openNotification(err, err);
		});
	}

	function loadFileFromCloud(uid:String) {
		// trace("load from cloud, path:", e.data);

		// final uid = e.data.uid;
		Server.getInstance().loadFile(uid).then((data) -> {
			openFromObj(data.content);
		});
	}

	function saveFileToCloud(uid:String, name:String) {
		// trace("save to cloud, path:", uid, name);

		// final uid = e.data.uid;
		// final name = e.data.name;
		final blob = new Blob([Json.stringify(getJson(), null, "  ")]);
		Server.getInstance().saveFile(uid, name, blob).then((data) -> {
			openNotification("儲存完成", "儲存完成");
		});
	}

	function saveFileNewToCloud(name:String) {
		final blob = new Blob([Json.stringify(getJson(), null, "  ")]);
		Server.getInstance().saveNewFile(name, blob).then((data) -> {
			openNotification("儲存完成", "儲存完成");
		});
	}

	public function openDialogAndSelectFile(cb:Dynamic->Void) {
		final input = Syntax.code("document.createElement")('input');
		input.type = 'file';

		input.onchange = function(e) {
			final file:Dynamic = e.target.files[0];
			if (file) {
				final reader = new FileReader();

				reader.onload = function(e) {
					cb(e.target.result);
				};

				reader.readAsText(file);
			}
		};

		input.click();
	}

	public function openFromObj(obj) {
		mainModel.clearAll();
		importSystemFromObj(obj);
	}

	function importEquipmentFromCSV(csv:Array<Record>) {
		for (index => value in csv) {
			if (index > 0) {
				final uid = value[0];
				final name = value[1];
				final areaUID = value[2];

				final equipment = mainModel.generateEquipment(uid, name);
				mainModel.addEquipment(equipment);
			}
		}
		updateEquipmentViews();
	}

	public function importFromCSV(csv:Array<Record>) {
		commandManager.addCommand(new ClearSelectRoomCommand(this));
		commandManager.addCommand(new ClearSelectEquipmentCommand(this));
		commandManager.addCommand(new ClearSelectPointCommand(this));

		final needCreateAreas:Map<String, Area> = [];
		final needCreateRooms:Map<String, Room> = [];
		final needCreateEquips:Map<String, Equipment> = [];
		final needCreatePoints:Map<String, Point> = [];
		final needCreateLayers:Map<String, Layer> = [];

		for (index => value in csv) {
			if (index > 0) {
				final point_uid = value[0];
				final point_name = value[1];
				final equip_uid = value[2];
				final equip_name = value[3];
				final area_uid = value[4];
				final area_name = value[5];
				final area_floor = Std.parseInt(value[6]);
				final room_uid = value[7];
				final room_name = value[8];
				final mesh_uid = value[9];
				final follow = (value[10] == "true");
				final layers = value[11].split(";");

				if (!needCreatePoints.exists(point_uid)) {
					var point = mainModel.getPointByUID(point_uid);
					if (point == null) {
						point = mainModel.generatePoint(point_uid, point_name);
					}
					point.equipmentUID = equip_uid;
					point.followEquipment = follow;
					point.areaUID = area_uid;

					point.layers = [];
					for (index => value in layers) {
						// ignore empty string
						if (value != "") {
							point.layers.push(value);
						}
					}
					needCreatePoints.set(point_uid, point);
				}

				if (!needCreateAreas.exists(area_uid)) {
					var area = mainModel.getAreaByUID(area_uid);
					if (area == null) {
						area = mainModel.generateArea(area_uid, area_name);
					}
					area.floor = area_floor;
					needCreateAreas.set(area_uid, area);
				}

				if (!needCreateRooms.exists(room_uid)) {
					var room = mainModel.getRoomByUID(room_uid);
					if (room == null) {
						room = mainModel.generateRoom(room_uid, room_name);
					}
					room.areaUID = area_uid;
					needCreateRooms.set(room_uid, room);
				}

				if (!needCreateEquips.exists(equip_uid)) {
					var equip = mainModel.getEquipmentByUID(equip_uid);
					if (equip == null) {
						equip = mainModel.generateEquipment(equip_uid, equip_name);
					}
					equip.roomUID = room_uid;
					equip.meshUID = mesh_uid;
					equip.followRoom = true;

					// equip.layers = [];
					// for (index => value in layers) {
					// 	// ignore empty string
					// 	if (value != "") {
					// 		equip.layers.push(value);
					// 	}
					// }
					needCreateEquips.set(equip_uid, equip);
				}

				for (index => value in layers) {
					if (!needCreateLayers.exists(value) && value != "") {
						final layer = mainModel.generateLayer(value, value);
						layer.visible = true;
						layer.color = Math.floor(Math.random() * 0xffffff);
						needCreateLayers.set(value, layer);
					}
				}
			}
		}

		for (key => value in needCreateAreas) {
			appendSystemLog("新增區域:" + value.uid);
			mainModel.addArea(value, false);
		}

		for (key => value in needCreateRooms) {
			appendSystemLog("新增房間:" + value.uid);
			mainModel.addRoom(value, false);
		}

		for (key => value in needCreateEquips) {
			appendSystemLog("新增設備:" + value.uid);
			mainModel.addEquipment(value, false);
		}

		for (key => value in needCreatePoints) {
			appendSystemLog("新增點位:" + value.uid);
			mainModel.addPoint(value, false);
		}

		for (key => value in needCreateLayers) {
			appendSystemLog("新增圖層:" + value.uid);
			mainModel.addLayer(value, false);
		}

		updateAreaList();
		resetRoomViews();
		resetEquipmentPointViews();
		updateLayerList();
	}

	function importFloorFromCSV(csv:Array<Record>) {
		for (index => value in csv) {
			if (index > 0) {
				final uid = value[0];
				final name = value[1];
				final floor = Std.parseInt(value[2]);

				final area = mainModel.generateArea(uid, name);
				area.floor = floor;

				mainModel.addArea(area);

				appendSystemLog("新增區域:" + name + "，請記得設置圖片");
			}
		}
		appendSystemLog("新增完成。請設置區域圖片");
		updateErrorLog();
	}

	// function importSystemFromCSV(csv:Array<Record>) {
	// final needCreateFirst:Map<String, Area> = [];
	// for (index => value in csv) {
	// 	if (index > 0) {
	// 		// final uid = value[0];
	// 		// final name = value[1];
	// 		final floorUID = value[2];
	// 		// final areaUID = value[3];
	// 		if (needCreateFirst.exists(floorUID)) {
	// 			continue;
	// 		}
	// 		final newArea = {
	// 			uid: floorUID,
	// 			name: "name",
	// 			floor: 1,
	// 			bytes: "",
	// 			width: 0,
	// 			height: 0,
	// 			equipments: []
	// 		}
	// 		needCreateFirst.set(floorUID, newArea);
	// 		// final equipment = {
	// 		// 	uid: uid,
	// 		// 	name: "設備_" + uid,
	// 		// 	x: 0,
	// 		// 	y: 0,
	// 		// 	points: [],
	// 		// 	layers: [],
	// 		// 	focus: true
	// 		// };
	// 		// commandManager.addCommand(new AddEquipmentCommand(this, areaUID, equipment));
	// 	}
	// }
	// for (key => value in needCreateFirst) {
	// 	mainModel.addArea(value.uid, value.name, value.floor, value.width, value.height, value.bytes, value.equipments);
	// }
	// }

	public function importSystemFromObj(obj:Dynamic) {
		obj = Json.parse(obj);

		final areas:Array<Area> = [];
		final areaMap = obj.uiModel.areas.h;
		for (index => value in Reflect.fields(areaMap)) {
			areas.push(Reflect.field(areaMap, value));
		}
		mainModel.addAreas(areas, false);

		final rooms:Array<Room> = [];
		final roomMap = obj.uiModel.rooms.h;
		for (index => value in Reflect.fields(roomMap)) {
			rooms.push(Reflect.field(roomMap, value));
		}
		mainModel.addRooms(rooms, false);

		final equipments:Array<Equipment> = [];
		final equipmentMap = obj.uiModel.equipments.h;
		for (index => value in Reflect.fields(equipmentMap)) {
			equipments.push(Reflect.field(equipmentMap, value));
		}
		mainModel.addEquipments(equipments, false);

		final points:Array<Point> = [];
		final pointMap = obj.uiModel.points.h;
		for (index => value in Reflect.fields(pointMap)) {
			points.push(Reflect.field(pointMap, value));
		}
		mainModel.addPoints(points, false);

		final layers:Array<Layer> = [];
		final layerMap = obj.uiModel.layers.h;
		for (index => value in Reflect.fields(layerMap)) {
			layers.push(Reflect.field(layerMap, value));
		}
		mainModel.addLayers(layers, false);

		canvasScaleMoveCompo.imgTransformParams = obj.uiView.imgTransformParams;

		updateAreaList();
		resetRoomViews();
		resetEquipmentPointViews();
		updateLayerList();

		mainModel.lastSelectedAreaUID = obj.uiModel.lastSelectedAreaUID;
		mainModel.lastSelectedRoomUID = obj.uiModel.lastSelectedRoomUID;
		mainModel.lastSelectedEquipmentUID = obj.uiModel.lastSelectedEquipmentUID;

		mainModel.showNoLayer = obj.uiModel.showNoLayer;
		btn_showNoLayer.value = mainModel.showNoLayer;

		// 如果要測試效能可以打開下面的代碼
		// for (i in 0...200) {
		// 	Timer.delay(() -> {
		// 		// trace(i);
		// 		tv_pointList.selectedIndex = i;
		// 		commandManager.addCommand(new SelectEquipmentCommand(this, tv_equipmentList.selectedItem.uid, isShiftDown));
		// 	}, i * 80);
		// }
	}

	public function getJson() {
		final center = {
			x: imageStrategy == null ? 0 : imageStrategy.getWidth() / 2,
			y: imageStrategy == null ? 0 : imageStrategy.getHeight() / 2
		};
		final imgTransformParams = canvasScaleMoveCompo.imgTransformParams;
		final json = {uiView: {center: center, imgTransformParams: imgTransformParams}, uiModel: mainModel.getJson()};
		return json;
	}

	public function saveFile(jsonObj:Dynamic) {
		final blob = new Blob([Json.stringify(jsonObj, null, "  ")]);
		final link = Syntax.code("document.createElement")('a');
		link.href = Syntax.code("URL.createObjectURL")(blob);
		link.download = 'output.json';

		Syntax.code("document.body.appendChild")(link);
		link.click();
		Syntax.code("document.body.removeChild")(link);
	}

	// function updateEquipmentViewColor() {
	// 	final lastUID = mainModel.lastSelectedEquipmentUID;
	// 	final equipItem = getItemFromListByUID(tv_equipmentList, lastUID);
	// 	if (equipItem == null)
	// 		return;
	// 	for (index => view in equipmentViews) {
	// 		final model = view.model;
	// 		final isNoLayer = model.layers.length == 0 && mainModel.showNoLayer;
	// 		var isOnLayer = false;
	// 		for (index => layerUID in model.layers) {
	// 			final layer = mainModel.getLayerByUID(layerUID);
	// 			if (layer == null) {
	// 				isOnLayer = true;
	// 				break;
	// 			}
	// 			if (layer.visible) {
	// 				isOnLayer = true;
	// 				break;
	// 			}
	// 		}
	// 		final hasLayerAndOnLayer = (!isNoLayer && isOnLayer);
	// 		// final currentColor = null;
	// 		// if (isNoLayer || hasLayerAndOnLayer) {
	// 		// 	final isFocus = view.model.uid == e.uid;
	// 		// 	currentColor = isFocus ? EquipmentView.FOCUS_COLOR : EquipmentView.NORMAL_COLOR;
	// 		// } else {
	// 		// 	currentColor = EquipmentView.NO_SHOW_COLOR;
	// 		// }
	// 		var currentColor = (isNoLayer || hasLayerAndOnLayer) ? EquipmentView.NORMAL_COLOR : EquipmentView.NO_SHOW_COLOR;
	// 		view.showHideBorder((isNoLayer || hasLayerAndOnLayer));
	// 		// final isFocus = view.model.uid == e.uid;
	// 		if (view.model.focus) {
	// 			currentColor = EquipmentView.FOCUS_COLOR;
	// 		}
	// 		view.changeColor(currentColor);
	// 	}
	// }

	function modelPosToViewPos(x:Int, y:Int) {
		final viewPos:Array<Float> = [x, y];
		final imgTransformParams = canvasScaleMoveCompo.imgTransformParams;

		// move
		viewPos[0] -= imgTransformParams[0];
		viewPos[1] -= imgTransformParams[1];

		// scale
		viewPos[0] *= imgTransformParams[2];
		viewPos[1] *= imgTransformParams[2];

		return viewPos;
	}

	function viewPosToModelPos(x:Float, y:Float) {
		final imgTransformParams = canvasScaleMoveCompo.imgTransformParams;
		final viewPos = [x, y];
		final offsetX = imgTransformParams[0];
		final offsetY = imgTransformParams[1];
		final scale = imgTransformParams[2];
		final modelPos = [
			Math.floor(viewPos[0] / scale + offsetX),
			Math.floor(viewPos[1] / scale + offsetY)
		];
		return modelPos;
	}

	function clearEquipmentModels() {
		mainModel.clearAllEquipments();
	}

	function clearEquipmentViews() {
		for (index => value in equipmentViews) {
			// 如果使用以下的方式移除view，他會清空value的記憶體
			// value.parentComponent.removeComponent(value);

			// 改爲使用物件池，不要顯示的先hide，要顯示時再show就好
			value.hide();
			value.removeAllListeners();
			equipmentViewPool.release(value);
		}
		equipmentViews = [];
	}

	function clearPointViews() {
		for (index => value in pointViews) {
			value.hide();
			value.removeAllListeners();
			pointViewPool.release(value);
		}
		pointViews = [];
	}

	function clearRoomViews() {
		for (index => value in roomViews) {
			// 如果使用以下的方式移除view，他會清空value的記憶體
			// value.parentComponent.removeComponent(value);

			value.hide();
			value.removeAllListeners();
			roomViewPool.release(value);
		}
		roomViews = [];
	}

	public function updateEquipmentList() {
		tv_equipmentList.dataSource.clear();

		// var focusUID = "";
		final datas = [];
		for (index => value in equipmentViews) {
			final model = value.model;
			final room = mainModel.getRoomByUID(model.roomUID);
			datas.push({
				uid: model.uid,
				name: model.name,
				room: room == null ? "-" : room.name,
				pos: model.x + ":" + model.y
			});

			// if (model.focus) {
			// 	focusUID = model.uid;
			// }
		}
		tv_equipmentList.dataSource.data = datas;

		// Tool.selectListByUID(tv_equipmentList, focusUID);
		Tool.selectListByUID(tv_equipmentList, mainModel.lastSelectedEquipmentUID);

		// if (datas.length == 0) {
		// 	tv_equipmentList.selectedIndex = -1;
		// 	mainModel.lastSelectedEquipmentUID = "";
		// } else {
		// 	Tool.selectListByUID(tv_equipmentList, mainModel.lastSelectedEquipmentUID);
		// }
	}

	public function updatePointList() {
		tv_pointList.dataSource.clear();

		// var focusUID = "";
		final datas = [];
		for (index => value in pointViews) {
			final model = value.model;
			final equipment = mainModel.getEquipmentByUID(model.equipmentUID);
			datas.push({
				uid: model.uid,
				name: model.name,
				equipment: equipment == null ? "-" : equipment.name,
				pos: model.x + ":" + model.y
			});

			// if (model.focus) {
			// 	focusUID = model.uid;
			// }
		}
		tv_pointList.dataSource.data = datas;

		// Tool.selectListByUID(tv_pointList, focusUID);
		Tool.selectListByUID(tv_pointList, mainModel.lastSelectedPointUID);

		// if (datas.length == 0) {
		// 	tv_pointList.selectedIndex = -1;
		// 	mainModel.lastSelectedPointUID = "";
		// } else {
		// 	Tool.selectListByUID(tv_pointList, mainModel.lastSelectedPointUID);
		// }

		lbl_pointCount.text = "數量:" + pointViews.length;
	}

	public function resetRoomViews() {
		clearRoomViews();

		final area = tv_areaList.selectedItem;
		if (area == null) {
			updateRoomList();
			return;
		}

		var showRoom = true;
		if (chk_filter.value) {
			showRoom = mainModel.isRoomPage();
		}

		if (!showRoom)
			return;

		final areaModel = mainModel.getAreaByUID(area.uid);

		for (index => uid in areaModel.rooms) {
			final model = mainModel.getRoomByUID(uid);

			// 從池子取出來的view是hide的狀態
			final view = roomViewPool.require();
			view.model = model;
			view.show();

			view.removeAllListeners();
			view.registerEvent(RoomView.ON_CLICK, onRoomViewClick);

			// 感覺有點bug，雙擊事件先不開啟
			// view.registerEvent(RoomView.ON_DblCLICK, onRoomViewDblClick);

			if (view.parentComponent == null) {
				box_equipmentContainer.addComponent(view);
			}
			roomViews.push(view);

			// 位置的設定在imageTransformUpdate方法内，這裏不做位置的設定
		}

		imageTransformUpdate();

		updateRoomList();
	}

	function onRoomViewClick(e:UIEvent) {
		final roomModel:Define.Room = e.data;
		final room = mainModel.getRoomByUID(roomModel.uid);

		final selects:Map<String, Room> = [];
		selects.set(room.uid, room);

		commandManager.addCommand(new ClearSelectEquipmentCommand(this));
		commandManager.addCommand(new SelectRoomCommand(this, selects, isShiftDown));
		commandManager.addCommand(new ChangeEditModeCommand(this, 0));
	}

	function onRoomViewDblClick(e:UIEvent) {
		final room = e.data;
		final selects:Map<String, Room> = [];
		selects.set(room.uid, room);
		openEditRoomView(selects);
	}

	function checkInLayer(layers:Array<String>) {
		var visible = false;
		for (index => value in layers) {
			final layer = mainModel.getLayerByUID(value);
			if (layer != null && layer.visible) {
				visible = true;
				break;
			}
		}

		if (layers.length == 0 && mainModel.showNoLayer) {
			visible = true;
		}
		return visible;
	}

	function checkAndShowPoint(areaModel:Area, pointModel:Point) {
		if (pointModel == null) {
			appendSystemLog("找不到點位，UID:" + value);
			return;
		}

		final isInArea = pointModel.areaUID == areaModel.uid;
		if (!isInArea) {
			return;
		}

		// 代表是設備附屬點位，不用顯示出來
		if (pointModel.followEquipment)
			return;

		if (checkInLayer(pointModel.layers)) {
			final pointView = pointViewPool.require();

			pointView.show();
			pointView.model = pointModel;

			pointView.removeAllListeners();
			pointView.registerEvent(PointView.ON_CLICK, onPointViewClick);

			// 感覺有點bug，雙擊事件先不開啟
			// pointView.registerEvent(PointView.ON_DBLCLICK, onPointViewDblClick);

			// 因爲改用物件池，所以只添加一次到場景，這裏沒這樣做的話，效能會隨著時間越來越差
			if (pointView.parentComponent == null) {
				box_equipmentContainer.addComponent(pointView);
			}
			pointViews.push(pointView);
		}
	}

	public function resetEquipmentPointViews() {
		clearEquipmentViews();
		clearPointViews();

		final areaItem = tv_areaList.selectedItem;
		if (areaItem != null) {
			final areaModel = mainModel.getAreaByUID(areaItem.uid);

			var showEquipment = true;
			var showPoint = true;
			if (chk_filter.value) {
				showEquipment = mainModel.isEquipmentPage();
				showPoint = mainModel.isPointPage();
			}

			if (showEquipment) {
				// for (index => roomUID in areaModel.rooms) {
				// 	final room = mainModel.getRoomByUID(roomUID);
				// 	for (index => equipUID in room.equipments) {
				// 		final equipmentModel = mainModel.getEquipmentByUID(equipUID);
				// 		if (equipmentModel == null) {
				// 			appendSystemLog("找不到設備，UID:" + equipUID);
				// 			continue;
				// 		}

				// 		if (checkInLayer(equipmentModel.layers)) {
				// 			// 從池子取出來的view是hide的狀態
				// 			final view = equipmentViewPool.require();
				// 			view.show();

				// 			view.model = equipmentModel;

				// 			view.removeAllListeners();
				// 			view.registerEvent(EquipmentView.ON_CLICK, onEquipmentViewClick);

				// 			// 感覺有點bug，雙擊事件先不開啟
				// 			// view.registerEvent(EquipmentView.ON_DBLCLICK, onEquipmentViewDblClick);

				// 			// 因爲改用物件池，所以只添加一次到場景，這裏沒這樣做的話，效能會隨著時間越來越差
				// 			if (view.parentComponent == null) {
				// 				box_equipmentContainer.addComponent(view);
				// 			}
				// 			equipmentViews.push(view);
				// 		}
				// 	}
				// }

				final equipments = mainModel.getEquipments();
				for (key => equipment in equipments) {
					if (!checkInLayer(equipment.layers))
						continue;
					if (equipment.areaUID == areaModel.uid) {
						final view = equipmentViewPool.require();
						view.model = equipment;
						view.show();

						view.removeAllListeners();
						view.registerEvent(EquipmentView.ON_CLICK, onEquipmentViewClick);

						// 感覺有點bug，雙擊事件先不開啟
						// view.registerEvent(EquipmentView.ON_DBLCLICK, onEquipmentViewDblClick);

						// 因爲改用物件池，所以只添加一次到場景，這裏沒這樣做的話，效能會隨著時間越來越差
						if (view.parentComponent == null) {
							box_equipmentContainer.addComponent(view);
						}
						equipmentViews.push(view);
					}
				}
			}

			if (showPoint) {
				final points = mainModel.getPoints();
				for (key => point in points) {
					final isInCurrentArea = (point.areaUID == areaModel.uid);
					if (isInCurrentArea) {
						checkAndShowPoint(areaModel, point);
					}
				}
			}
			// 位置的設定在updateEquipmentList方法内，這裏不做位置的設定
		}

		imageTransformUpdate();
		updateEquipmentList();
		updatePointList();
	}

	function onEquipmentViewClick(e:UIEvent) {
		final model = mainModel.getEquipmentByUID(e.data.uid);
		final selects:Map<String, Equipment> = [];
		selects.set(model.uid, model);

		commandManager.addCommand(new ClearSelectPointCommand(this));
		commandManager.addCommand(new SelectEquipmentCommand(this, selects, isShiftDown));
		commandManager.addCommand(new ChangeEditModeCommand(this, 1));
	}

	function onEquipmentViewDblClick(e:UIEvent) {
		final item = tv_equipmentList.selectedItem;
		if (item == null)
			return;

		final model = mainModel.getEquipmentByUID(item.uid);
		if (model == null)
			return;

		final models = new Map<String, Equipment>();
		models.set(model.uid, model);
		openEditEquipmentView(models);
	}

	function onPointViewClick(e:UIEvent) {
		final model = mainModel.getPointByUID(e.data.uid);

		final selects:Map<String, Point> = [];
		selects.set(model.uid, model);

		commandManager.addCommand(new SelectPointCommand(this, selects, isShiftDown));
		commandManager.addCommand(new ChangeEditModeCommand(this, 2));
	}

	function onPointViewDblClick(e:UIEvent) {
		final model = e.data;
		final models = new Map<String, Point>();
		models.set(model.uid, model);
		openEditPointView(models);
	}

	function updateImagePosScale() {
		final imgTransformParams = canvasScaleMoveCompo.imgTransformParams;
		final x = imgTransformParams[0];
		final y = imgTransformParams[1];
		final scale = imgTransformParams[2];

		if (imageStrategy != null) {
			imageStrategy.transformUpdate(x, y, scale);
		}
	}

	public function updateEquipmentViews() {
		final area = tv_areaList.selectedItem;
		if (area == null)
			return;

		for (index => view in equipmentViews) {
			final model = view.model;

			var viewPos = null;
			// if (model.followRoom) {
			// 	final room = mainModel.getRoomByUID(model.roomUID);
			// 	final followId = room.equipments.indexOf(model.uid);
			// 	final fx = (followId % 10) * 20;
			// 	final fy = Math.floor(followId / 10) * 20 + 60;
			// 	viewPos = modelPosToViewPos(room.x + fx, room.y + fy);
			// } else {
			// 	viewPos = modelPosToViewPos(model.x, model.y);
			// }
			viewPos = modelPosToViewPos(model.x, model.y);
			view.left = viewPos[0];
			view.top = viewPos[1];

			final room = mainModel.getRoomByUID(model.roomUID);
			final showHightlight = room != null && room.focus;
			view.showHightlight(showHightlight);
		}
	}

	public function updatePointViews() {
		final area = tv_areaList.selectedItem;
		if (area == null)
			return;
		for (index => view in pointViews) {
			final model = view.model;
			final viewPos = modelPosToViewPos(model.x, model.y);
			view.left = viewPos[0];
			view.top = viewPos[1];

			final equipment = mainModel.getEquipmentByUID(model.equipmentUID);
			if (equipment != null) {
				view.showHightlight(equipment.focus);
			} else {
				view.showHightlight(false);
			}
		}
	}

	public function updateRoomViews() {
		final area = tv_areaList.selectedItem;
		if (area == null)
			return;

		for (index => view in roomViews) {
			final model = view.model;
			final viewPos = modelPosToViewPos(model.x, model.y);

			view.left = viewPos[0];
			view.top = viewPos[1];
		}
	}

	// function loadSVG() {
	// 	final url = "./assets/testSVG2.svg"; // 本地 SVG 文件的路径
	// 	final request = new XMLHttpRequest();
	// 	request.onreadystatechange = function() {
	// 		if (request.readyState == 4) {
	// 			if (request.status == 200) {
	// 				final svgData = request.responseText;
	// 				displaySVG(svgData);
	// 			} else {
	// 				trace("Error: " + request.status);
	// 			}
	// 		}
	// 	};
	// 	request.open("GET", url, true);
	// 	request.send();
	// }

	function loadImg() {
		// final url = "./assets/testSVG.svg"; // 本地 SVG 文件的路径
		// final file = input.files[0];

		// // 读取文件内容
		// final reader = new FileReader();
		// reader.onload = function(event) {
		// 	// 创建图像元素
		// 	final img:ImageElement = cast(Browser.document.createElement('img'), ImageElement);
		// 	img.src = event.target.result;

		// 	// 将图像添加到文档
		// 	Browser.document.body.appendChild(img);
		// };
		// reader.readAsDataURL(file);

		// 创建文件输入元素
		final input:InputElement = cast(Browser.document.createElement('input'), InputElement);
		input.type = 'file';
		input.accept = "image/*";

		input.onchange = function(e) {
			if (input.files.length > 0) {
				final file = input.files[0];

				// 读取文件内容
				final reader = new FileReader();
				reader.onload = function(event) {
					// 创建图像元素
					final img:ImageElement = cast(Browser.document.createElement('img'), ImageElement);
					img.src = event.target.result;

					// 将图像添加到文档
					Browser.document.body.appendChild(img);
				};
				reader.readAsDataURL(file);
			}
		};

		// 模拟点击文件输入元素
		input.click();
	}

	public function displayArea(uid:String) {
		final area = mainModel.getAreaByUID(uid);
		if (area == null)
			return;

		disabled = true;
		box_equipmentContainer.hide();

		clearImageContainer();

		function callback() {
			resetEquipmentPointViews();
			resetRoomViews();
			updateLayerList();
			disabled = false;
			box_equipmentContainer.show();
		}

		displayImage(area).finally(callback).catchError((msg) -> {
			appendErrorLog(msg);
		});
	}

	public function displayImage(area:Area):Promise<Dynamic> {
		imageStrategy = null;
		if (area.isPNG) {
			imageStrategy = pngStrategy;
		}
		if (area.isSVG) {
			imageStrategy = svgStrategy;
		}
		if (area.isPDF) {
			imageStrategy = pdfStrategy;
		}
		if (imageStrategy == null) {
			return Promise.reject("沒有圖片策略");
		}
		if (area.bytes == "") {
			return Promise.reject("沒有圖片資料");
		}
		return imageStrategy.displayImage(area.bytes, box_imageContainer.element);
	}

	public function updateAreaList() {
		tv_areaList.dataSource.clear();

		final datas = [];

		final areaList:Map<String, Area> = mainModel.getAreas();
		for (index => value in areaList) {
			datas.push({uid: value.uid, name: value.name, floor: value.floor});
		}
		tv_areaList.dataSource.data = datas;

		// 如果被清空，需要重置model的uid
		if (datas.length == 0) {
			tv_areaList.selectedIndex = -1;
			// mainModel.lastSelectedAreaUID = "";
		}
	}

	function updateRoomList() {
		tv_roomList.dataSource.clear();

		final item = tv_areaList.selectedItem;
		if (item == null)
			return;
		final areaUID = tv_areaList.selectedItem.uid;
		final area = mainModel.getAreaByUID(areaUID);
		if (area == null)
			return;

		final datas = [];
		for (key => value in area.rooms) {
			final room = mainModel.getRoomByUID(value);
			datas.push({
				uid: room.uid,
				name: room.name,
				area: area.name,
				pos: room.x + ":" + room.y
			});
		}
		tv_roomList.dataSource.data = datas;

		// 如果被清空，需要重置model的uid
		if (datas.length == 0) {
			tv_roomList.selectedIndex = -1;
			mainModel.lastSelectedRoomUID = "";
		}
	}

	public function updateLayerList() {
		tv_layerList.dataSource.clear();

		final datas = [];
		final layers:Map<String, Layer> = mainModel.getLayers();
		for (index => value in layers) {
			var equipmentCount = 0;
			// for (index => equipmentView in equipmentViews) {
			// 	if (equipmentView.model.layers.indexOf(value.uid) > -1) {
			// 		equipmentCount++;
			// 	}
			// }
			for (key => equipment in mainModel.getEquipments()) {
				if (equipment.layers.indexOf(value.uid) > -1) {
					equipmentCount++;
				}
			}

			var pointCount = 0;
			// for (index => pointView in pointViews) {
			// 	if (pointView.model.layers.indexOf(value.uid) > -1) {
			// 		pointCount++;
			// 	}
			// }
			for (key => point in mainModel.getPoints()) {
				if (point.layers.indexOf(value.uid) > -1) {
					pointCount++;
				}
			}

			datas.push({
				uid: value.uid,
				name: value.name,
				count: equipmentCount + pointCount,
				visible: value.visible,
				decribe: value.describe
			});
		}

		tv_layerList.dataSource.data = datas;
	}

	var isPDFRendering = false;

	function imageTransformUpdate() {
		updateImagePosScale();
		updateEquipmentViews();
		updatePointViews();
		updateRoomViews();
	}

	public function clearImageContainer() {
		for (i in 0...box_imageContainer.element.children.length) {
			final child = box_imageContainer.element.children[i];

			// why null?
			if (child == null) {
				continue;
			}
			child.remove();
		}
	}

	// public function removeArea(uid:String) {
	// 	commandManager.addCommand(new RemoveAreaCommand(this, uid));
	// }

	// public function removeRoom() {
	// 	commandManager.addCommand(new RemoveRoomCommand(this));
	// }

	// public function removeEquipment() {
	// 	commandManager.addCommand(new RemoveEquipmentCommand(this));
	// }

	// public function removePoint() {
	// 	commandManager.addCommand(new RemovePointCommand(this));
	// }

	public function appendSystemLog(log) {
		if (systemLogs.length > systemLogMaxCount) {
			systemLogs.pop();
		}
		systemLogs.unshift(log);

		var logString = "";
		for (index => value in systemLogs) {
			logString += value + "\n";
		}

		lbl_systemLog.text = logString;
	}

	public function clearSystemLog() {
		while (systemLogs.length > 0) {
			systemLogs.pop();
		}
		lbl_systemLog.text = "";
	}

	function updateErrorLog() {
		errorLogs = [];
		for (key => value in mainModel.getAreas()) {
			final noMap = value.bytes == "";
			if (noMap) {
				final errorLog = "樓層:" + value.name + "缺失地圖";
				appendErrorLog(errorLog);
			}
		}
	}

	public function appendErrorLog(log) {
		if (errorLogs.length > systemLogMaxCount) {
			errorLogs.pop();
		}
		errorLogs.unshift(log);

		var logString = "";
		for (index => value in errorLogs) {
			logString += value + "\n";
		}

		lbl_errorLog.text = logString;
	}

	function clearAllView() {
		final imgTransformParams = canvasScaleMoveCompo.imgTransformParams;
		imgTransformParams[0] = 0;
		imgTransformParams[1] = 0;
		imgTransformParams[2] = 1;

		clearImageContainer();
		updateAreaList();
		updateRoomList();
		updateLayerList();
		resetRoomViews();
		resetEquipmentPointViews();

		// showAreaProps(null);
		// showRoomProps(null);
		// showEquipmentProps(null);
	}

	public function onAreaAdd(e:CustomEvent):Void {
		updateAreaAndReset();
	}

	public function onAreaRemove(e:CustomEvent):Void {
		updateAreaAndReset();
	}

	public function onAreaEdit(e:CustomEvent):Void {
		final area:Area = e.detail;
		updateAreaView(area);
	}

	public function onLayerAdd(e:CustomEvent):Void {
		updateLayerList();
	}

	public function onLayerRemove(e:CustomEvent):Void {
		updateLayerList();
	}

	public function onLayerEdit(e:CustomEvent):Void {
		updateLayerList();
		resetEquipmentPointViews();
	}

	public function onRoomAdd(e:CustomEvent):Void {
		changeRoomView();
	}

	public function onRoomRemove(e:CustomEvent):Void {
		changeRoomView();
	}

	public function onRoomEdit(e:CustomEvent):Void {
		changeRoomView();
	}

	public function onEquipmentAdd(e:CustomEvent):Void {
		resetEquipmentPointViews();
	}

	public function onEquipmentRemove(e:CustomEvent):Void {
		resetEquipmentPointViews();
	}

	public function onEquipmentClear(e:CustomEvent):Void {
		resetEquipmentPointViews();
	}

	public function onEquipmentEdit(e:CustomEvent):Void {
		resetEquipmentPointViews();

		// 這個目前有效能問題，先關閉
		// updateLayerList();
	}

	public function onPointAdd(e:CustomEvent):Void {
		resetEquipmentPointViews();
	}

	public function onPointRemove(e:CustomEvent):Void {
		resetEquipmentPointViews();
	}

	public function onPointEdit(e:CustomEvent):Void {
		resetEquipmentPointViews();

		// 這個目前有效能問題，先關閉
		// updateLayerList();
	}

	public function onAttachmentAdd(e:CustomEvent):Void {}

	public function onAttachmentRemove(e:CustomEvent):Void {}

	public function onAttachmentEdit(e:CustomEvent):Void {}

	public function onShowLayerChange(e:CustomEvent):Void {
		resetEquipmentPointViews();
	}

	public function onClear(e:CustomEvent):Void {
		clearAllView();
	}

	public function onLastSelectAreaChange(e:CustomEvent):Void {
		changeAreaView();
	}

	public function onLastSelectPointChange(e:CustomEvent):Void {
		Tool.selectListByUID(tv_pointList, mainModel.lastSelectedPointUID);
	}

	public function onLastSelectEquipmentChange(e:CustomEvent):Void {
		Tool.selectListByUID(tv_equipmentList, mainModel.lastSelectedEquipmentUID);
	}

	public function onLastSelectRoomChange(e:CustomEvent):Void {
		Tool.selectListByUID(tv_roomList, mainModel.lastSelectedRoomUID);
	}

	public function onLastSelectLayerChange(e:CustomEvent):Void {
		// Tool.selectListByUID(tv_layerList, mainModel.lastSelectedLayerUID);
	}

	public function onRequestStart(e:CustomEvent):Void {
		disabled = true;
		// openNotification("請求中…", "請求中…");
	}

	public function onRequestSuccess(e:CustomEvent):Void {
		disabled = false;
		// openNotification("請求完畢", "請求完畢");
	}

	public function onRequestFailed(e:CustomEvent):Void {
		disabled = false;
		saveFile(getJson());
		openNotification("請求發生問題", "請求發生問題，下載本地端檔案");
	}

	// public function onRequestConnectFailed(e:CustomEvent):Void{
	// 	disabled = false;
	// 	saveFile(getJson());
	// 	openNotification("請求發生問題", "請求發生問題，下載本地端檔案");
	// }

	public function onFileListSaveClick(e:UIEvent):Void {
		final uid:String = e.data.uid;
		final name:String = e.data.name;
		saveFileToCloud(uid, name);
	}

	public function onFileListSaveNewClick(e:UIEvent):Void {
		final name:String = e.data.name;
		saveFileNewToCloud(name);
	}

	public function onFileListLoadClick(e:UIEvent):Void {
		final uid:String = e.data.uid;
		loadFileFromCloud(uid);
	}
}
