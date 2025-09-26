import js.html.CustomEvent;
import js.html.Event;
import js.html.ReferrerPolicy;
import interfaces.IEventTarget;
import js.html.EventTarget;
import haxe.Json;
import Define.Area;
import Define.Equipment;
import Define.Layer;
import Define.Point;
import Define.Rect;
import Define.Room;

class MainModel implements IEventTarget {
	public static final ON_LAST_SELECT_AREA_CHANGE = "ON_LAST_SELECT_AREA_CHANGE";
	public static final ON_LAST_SELECT_ROOM_CHANGE = "ON_LAST_SELECT_ROOM_CHANGE";
	public static final ON_LAST_SELECT_EQUIPMENT_CHANGE = "ON_LAST_SELECT_EQUIPMENT_CHANGE";
	public static final ON_LAST_SELECT_POINT_CHANGE = "ON_LAST_SELECT_POINT_CHANGE";
	public static final ON_SHOW_LAYER_CHANGE = "ON_SHOW_LAYER_CHANGE";
	public static final ON_AREA_ADD = "ON_AREA_ADD";
	public static final ON_ROOM_ADD = "ON_ROOM_ADD";
	public static final ON_EQUIPMENT_ADD = "ON_EQUIPMENT_ADD";
	public static final ON_POINT_ADD = "ON_POINT_ADD";
	public static final ON_LAYER_ADD = "ON_LAYER_ADD";
	public static final ON_AREA_EDIT = "ON_AREA_EDIT";
	public static final ON_ROOM_EDIT = "ON_ROOM_EDIT";
	public static final ON_EQUIPMENT_EDIT = "ON_EQUIPMENT_EDIT";
	public static final ON_POINT_EDIT = "ON_POINT_EDIT";
	public static final ON_LAYER_EDIT = "ON_LAYER_EDIT";
	public static final ON_AREA_REMOVE = "ON_AREA_REMOVE";
	public static final ON_ROOM_REMOVE = "ON_ROOM_REMOVE";
	public static final ON_EQUIPMENT_REMOVE = "ON_EQUIPMENT_REMOVE";
	public static final ON_POINT_REMOVE = "ON_POINT_REMOVE";
	public static final ON_LAYER_REMOVE = "ON_LAYER_REMOVE";
	public static final ON_EQUIPMENT_CLEAR = "ON_EQUIPMENT_CLEAR";
	public static final ON_CLEAR = "ON_CLEAR";

	private static final instance = new MainModel();

	private final areaMap:Map<String, Area> = new Map();
	private final roomMap:Map<String, Room> = new Map();
	private final layerMap:Map<String, Layer> = new Map();
	private final equipmentMap:Map<String, Equipment> = new Map();
	private final pointMap:Map<String, Point> = new Map();

	// private final attachedPointMap:Map<String, AttachedPoint> = new Map();
	public var isHotkeyEnabled = true;
	public var lastSelectedPage = 0;

	public final evt = new EventTarget();

	@:isVar
	public var lastSelectedAreaUID(default, set):String = "";

	function set_lastSelectedAreaUID(uid:String) {
		lastSelectedAreaUID = uid;
		evt.dispatchEvent(new Event(ON_LAST_SELECT_AREA_CHANGE));
		return lastSelectedAreaUID;
	}

	// @:isVar
	// public var lastSelectedLayerUID(default, set):String = "";
	// function set_lastSelectedLayerUID(uid:String) {
	// 	lastSelectedLayerUID = uid;
	// 	dispatch(new UIEvent(ON_LAST_SELECTED_LAYER_CHANGE, false, lastSelectedLayerUID));
	// 	return lastSelectedLayerUID;
	// }
	// 這個參數代表最後一次點選的場所（包含roomView, tv_roomList)
	@:isVar
	public var lastSelectedRoomUID(default, set):String = "";

	function set_lastSelectedRoomUID(uid:String) {
		lastSelectedRoomUID = uid;
		evt.dispatchEvent(new Event(ON_LAST_SELECT_ROOM_CHANGE));
		return lastSelectedRoomUID;
	}

	// 這個參數代表最後一次點選的設備（包含equipmentView, tv_equipmentList)
	@:isVar
	public var lastSelectedEquipmentUID(default, set):String = "";

	function set_lastSelectedEquipmentUID(uid:String) {
		lastSelectedEquipmentUID = uid;
		evt.dispatchEvent(new Event(ON_LAST_SELECT_EQUIPMENT_CHANGE));
		return lastSelectedEquipmentUID;
	}

	// 這個參數代表最後一次點選的點位（包含pointView, tv_pointList）
	@:isVar
	public var lastSelectedPointUID(default, set):String = "";

	function set_lastSelectedPointUID(uid:String) {
		lastSelectedPointUID = uid;
		evt.dispatchEvent(new Event(ON_LAST_SELECT_POINT_CHANGE));
		return lastSelectedPointUID;
	}

	@:isVar
	public var showNoLayer(default, set):Bool = true;

	function set_showNoLayer(show) {
		showNoLayer = show;
		evt.dispatchEvent(new Event(ON_SHOW_LAYER_CHANGE));
		return showNoLayer;
	}

	public function getUID() {
		final timeString = Date.now().getTime() + "";
		final rand = Math.floor(Math.random() * 10000) + "";
		return timeString + "_" + rand;
	}

	private function new() {}

	public static function getInstance() {
		return instance;
	}

	public function getAreas():Map<String, Area> {
		return cloneJsonObj(areaMap);
	}

	public function getRooms():Map<String, Room> {
		return cloneJsonObj(roomMap);
	}

	public function getLayers():Map<String, Layer> {
		return cloneJsonObj(layerMap);
	}

	public function getEquipments():Map<String, Equipment> {
		return cloneJsonObj(equipmentMap);
	}

	public function getPoints():Map<String, Point> {
		return cloneJsonObj(pointMap);
	}

	// public function getAttachedPoints():Map<String, AttachedPoint> {
	// 	return cloneJsonObj(attachedPointMap);
	// }

	public function addArea(area:Area, emit = true) {
		if (areaMap.exists(area.uid)) {
			editArea(area, emit);
			return;
		}
		areaMap.set(area.uid, area);
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_AREA_ADD, {detail: area}));
		}
	}

	public function addAreas(areas:Array<Area>, emit = true) {
		for (index => value in areas) {
			addArea(value, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_AREA_ADD,  {detail: areas}));
		}
	}

	public function addRoom(room:Room, emit = true) {
		if (roomMap.exists(room.uid)) {
			editRoom(room, emit);
			return;
		}

		roomMap.set(room.uid, room);

		final area = areaMap.get(room.areaUID);
		if (area != null) {
			final hasRoom = area.rooms.indexOf(room.uid) > -1;
			if (!hasRoom) {
				area.rooms.push(room.uid);
			}
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_ROOM_ADD, {detail: room}));
		}
	}

	public function addRooms(rooms:Array<Room>, emit = true) {
		for (index => value in rooms) {
			addRoom(value, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_ROOM_ADD, {detail: rooms}));
		}
	}

	public function addEquipment(equipment:Equipment, emit = true) {
		if (equipmentMap.exists(equipment.uid)) {
			editEquipment(equipment, emit);
			return;
		}

		final room = roomMap.get(equipment.roomUID);
		if (room != null) {
			final hasEquip = room.equipments.indexOf(equipment.uid) > -1;
			if (!hasEquip) {
				room.equipments.push(equipment.uid);
			}
		}
		equipmentMap.set(equipment.uid, equipment);

		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_EQUIPMENT_ADD, {detail: equipment}));
		}
	}

	public function addEquipments(equipments:Array<Equipment>, emit = true) {
		for (index => value in equipments) {
			addEquipment(value, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_EQUIPMENT_ADD, {detail: equipments}));
		}
	}

	// public function addAttachedPoint(point:AttachedPoint, emit = true) {
	// 	if (attachedPointMap.exists(point.uid))
	// 		return;
	// 	final equipment = equipmentMap.get(point.equipmentUID);
	// 	if (equipment == null)
	// 		return;
	// 	final hasPoint = equipment.attachedPoints.indexOf(point.uid) > -1;
	// 	if (!hasPoint) {
	// 		equipment.attachedPoints.push(point.uid);
	// 	}
	// 	attachedPointMap.set(point.uid, point);
	// 	if (emit) {
	// 		dispatch(new UIEvent(ON_ATTACHEDPOINT_ADD, false, pointMap));
	// 	}
	// }
	// public function addAttachedPoints(points:Array<AttachedPoint>, emit = true) {
	// 	for (index => value in points) {
	// 		addAttachedPoint(value, false);
	// 	}
	// 	if (emit) {
	// 		dispatch(new UIEvent(ON_ATTACHEDPOINT_ADD, false, pointMap));
	// 	}
	// }

	public function addPoint(point:Point, emit = true) {
		if (pointMap.exists(point.uid)) {
			editPoint(point, emit);
			return;
		}

		final equipment = equipmentMap.get(point.equipmentUID);
		if (equipment != null) {
			final hasPoint = equipment.points.indexOf(point.uid) > -1;
			if (!hasPoint) {
				equipment.points.push(point.uid);
			}
		}

		// final room = getRoomByUID(point.roomUID);
		// if (room == null)
		// 	return;

		pointMap.set(point.uid, point);
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_POINT_ADD, {detail: point}));
		}
	}

	public function addPoints(points:Array<Point>, emit = true) {
		for (index => value in points) {
			addPoint(value, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_POINT_ADD, {detail: points}));
		}
	}

	public function addLayer(layer:Layer, emit = true) {
		if (layerMap.exists(layer.uid))
			return;

		layerMap.set(layer.uid, layer);
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_LAYER_ADD, {detail: layer}));
		}
	}

	public function addLayers(layers:Array<Layer>, emit = true) {
		for (index => value in layers) {
			addLayer(value, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_LAYER_ADD, {detail: layers}));
		}
	}

	public function editArea(editArea:Area, emit = true) {
		final area = areaMap.get(editArea.uid);
		if (area == null)
			return;
		area.name = editArea.name;
		area.bytes = editArea.bytes;
		area.width = editArea.width;
		area.height = editArea.height;
		area.rooms = editArea.rooms.copy();
		area.floor = editArea.floor;
		area.isSVG = editArea.isSVG;
		area.isPDF = editArea.isPDF;
		area.isPNG = editArea.isPNG;
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_AREA_EDIT, {detail: area}));
		}
	}

	public function editEquipment(editEquipment:Equipment, emit = true) {
		final equipment = equipmentMap.get(editEquipment.uid);
		if (equipment == null)
			return;

		// 如果編輯了room
		if (equipment.roomUID != editEquipment.roomUID) {
			var room = roomMap.get(equipment.roomUID);
			if (room != null) {
				room.equipments.remove(equipment.uid);
			}
			room = roomMap.get(editEquipment.roomUID);
			if (room != null) {
				room.equipments.push(equipment.uid);
			}
			equipment.roomUID = editEquipment.roomUID;
		}

		equipment.name = editEquipment.name;
		equipment.x = editEquipment.x;
		equipment.y = editEquipment.y;
		equipment.areaUID = editEquipment.areaUID;
		equipment.meshUID = editEquipment.meshUID;
		equipment.followRoom = editEquipment.followRoom;
		equipment.points = editEquipment.points;
		equipment.layers = editEquipment.layers;
		equipment.focus = editEquipment.focus;

		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_EQUIPMENT_EDIT, {detail: equipment}));
		}
	}

	public function editEquipments(editEquipments:Map<String, Equipment>, emit = true) {
		for (key => edit in editEquipments) {
			editEquipment(edit, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_EQUIPMENT_EDIT, {detail: editEquipments}));
		}
	}

	// public function editAttachedPoint(editPoint:AttachedPoint, emit = true) {
	// 	final point = pointMap.get(editPoint.uid);
	// 	if (point == null)
	// 		return;
	// 	// 如果編輯了equipment
	// 	if (point.equipmentUID != editPoint.equipmentUID) {
	// 		var equipment = equipmentMap.get(point.equipmentUID);
	// 		if (equipment != null) {
	// 			equipment.points.remove(point.uid);
	// 		}
	// 		equipment = equipmentMap.get(editPoint.equipmentUID);
	// 		if (equipment != null) {
	// 			equipment.points.push(point.uid);
	// 		}
	// 		point.equipmentUID = editPoint.equipmentUID;
	// 	}
	// 	point.name = editPoint.name;
	// 	point.equipmentUID = editPoint.equipmentUID;
	// 	if (emit) {
	// 		dispatch(new UIEvent(ON_ATTACHEDPOINT_EDIT, false, point));
	// 	}
	// }
	// public function editAttachedPoints(editPoints:Map<String, AttachedPoint>) {
	// 	for (key => value in editPoints) {
	// 		editAttachedPoint(value, false);
	// 	}
	// 	dispatch(new UIEvent(ON_ATTACHEDPOINT_EDIT, false, pointMap));
	// }

	public function editPoint(editPoint:Point, emit = true) {
		final point = pointMap.get(editPoint.uid);
		if (point == null)
			return;
		// 如果編輯了equipment
		if (point.equipmentUID != editPoint.equipmentUID) {
			var equipment = equipmentMap.get(point.equipmentUID);
			if (equipment != null) {
				equipment.points.remove(point.uid);
			}
			equipment = equipmentMap.get(editPoint.equipmentUID);
			if (equipment != null) {
				equipment.points.push(point.uid);
			}
			point.equipmentUID = editPoint.equipmentUID;
		}
		point.name = editPoint.name;
		point.x = editPoint.x;
		point.y = editPoint.y;
		point.focus = editPoint.focus;
		point.areaUID = editPoint.areaUID;
		point.equipmentUID = editPoint.equipmentUID;
		point.followEquipment = editPoint.followEquipment;
		point.layers = cloneJsonObj(editPoint.layers);
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_POINT_EDIT, {detail: point}));
		}
	}

	public function editPoints(editPoints:Map<String, Point>, emit = true) {
		for (key => value in editPoints) {
			editPoint(value, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_POINT_EDIT, {detail: editPoints}));
		}
	}

	public function editLayer(editLayer:Layer, emit = true) {
		final layer = layerMap.get(editLayer.uid);
		if (layer == null)
			return;
		layer.name = editLayer.name;
		layer.color = editLayer.color;
		layer.describe = editLayer.describe;
		layer.visible = editLayer.visible;
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_LAYER_EDIT, {detail: layer}));
		}
	}

	public function editLayers(editLayers:Map<String, Layer>) {
		for (key => value in editLayers) {
			editLayer(value, false);
		}
		evt.dispatchEvent(new CustomEvent(ON_LAYER_EDIT, {detail: editLayers}));
	}

	public function editRoom(editRoom:Room, emit = true) {
		final room = roomMap.get(editRoom.uid);
		if (room == null)
			return;
		room.name = editRoom.name;
		room.focus = editRoom.focus;
		room.x = editRoom.x;
		room.y = editRoom.y;
		room.areaUID = editRoom.areaUID;
		room.equipments = editRoom.equipments.copy();
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_ROOM_EDIT, {detail: room}));
		}
	}

	public function editRooms(editRooms:Map<String, Room>, emit = true) {
		for (index => edit in editRooms) {
			editRoom(edit, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_ROOM_EDIT, {detail: editRooms}));
		}
	}

	public function removeArea(uid:String, emit = true) {
		final area = areaMap.get(uid);
		if (area == null)
			return;

		// 這裏要clone的原因是area.rooms在remove的途中會修改到長度，這裏確保每一個都會刪除到
		removeRooms(cloneJsonObj(area.rooms));

		areaMap.remove(uid);

		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_AREA_REMOVE, {detail: uid}));
		}
	}

	public function removeAreas(areas:Array<String>, emit = true) {
		for (index => value in areas) {
			removeArea(value, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_AREA_REMOVE, {detail: areas}));
		}
	}

	public function removeRoom(uid:String, emit = true) {
		final room = roomMap.get(uid);
		if (room == null)
			return;
		if (room.areaUID != "") {
			final area = areaMap.get(room.areaUID);
			area.rooms.remove(room.uid);
		}

		// 這裏要clone的原因是room.equipments在remove的途中會修改到長度，這裏確保每一個都會刪除到
		removeEquipments(cloneJsonObj(room.equipments));

		roomMap.remove(uid);
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_ROOM_REMOVE, {detail: uid}));
		}
	}

	public function removeRooms(rooms:Array<String>, emit = true) {
		for (index => value in rooms) {
			removeRoom(value, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_ROOM_REMOVE));
		}
	}

	public function removeEquipment(equipmentUID:String, emit = true) {
		final equipment = equipmentMap.get(equipmentUID);
		if (equipment == null) {
			return;
		}
		final room = roomMap.get(equipment.roomUID);
		if (room != null) {
			room.equipments.remove(equipment.uid);
		}

		// 這裏要clone的原因是equipment.points在remove的途中會修改到長度，這裏確保每一個都會刪除到
		removePoints(cloneJsonObj(equipment.points), false);

		equipmentMap.remove(equipment.uid);
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_EQUIPMENT_REMOVE, {detail: equipmentUID}));
		}
	}

	public function removeEquipments(equipments:Array<String>, emit = true) {
		for (index => value in equipments) {
			removeEquipment(value, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_EQUIPMENT_REMOVE));
		}
	}

	// public function removeAttachedPoint(pointUID:String, emit = true) {
	// 	final point = attachedPointMap.get(pointUID);
	// 	if (point == null)
	// 		return;
	// 	final equipment = equipmentMap.get(point.equipmentUID);
	// 	if (equipment == null)
	// 		return;
	// 	equipment.attachedPoints.remove(point.uid);
	// 	attachedPointMap.remove(point.uid);
	// 	if (emit) {
	// 		dispatch(new UIEvent(ON_ATTACHEDPOINT_REMOVE));
	// 	}
	// }
	// public function removeAttachedPoints(points:Array<String>, emit = true) {
	// 	for (index => value in points) {
	// 		removeAttachedPoint(value, false);
	// 	}
	// 	if (emit) {
	// 		dispatch(new UIEvent(ON_ATTACHEDPOINT_REMOVE));
	// 	}
	// }

	public function removePoint(pointUID:String, emit = true) {
		final point = pointMap.get(pointUID);
		if (point == null)
			return;
		final equipment = equipmentMap.get(point.equipmentUID);
		if (equipment != null) {
			equipment.points.remove(point.uid);
		}
		pointMap.remove(point.uid);
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_POINT_REMOVE, {detail: pointUID}));
		}
	}

	public function removePoints(points:Array<String>, emit = true) {
		for (index => value in points) {
			removePoint(value, false);
		}
		if (emit) {
			evt.dispatchEvent(new CustomEvent(ON_POINT_REMOVE));
		}
	}

	public function removeLayerByUID(uid:String) {
		removeLayerInEquipments(uid);
		removeLayerInPoints(uid);
		layerMap.remove(uid);
		evt.dispatchEvent(new CustomEvent(ON_LAYER_REMOVE, {detail: layerMap}));
	}

	public function getRoomByUID(uid:String):Room {
		final room = roomMap.get(uid);
		if (room == null)
			return null;
		return cloneJsonObj(room);
	}

	public function getEquipmentByUID(uid:String):Equipment {
		final equip = equipmentMap.get(uid);
		if (equip == null)
			return null;
		return cloneJsonObj(equip);
	}

	// public function getAttachedPointByUID(uid:String):AttachedPoint {
	// 	final point = attachedPointMap.get(uid);
	// 	if (point == null)
	// 		return null;
	// 	return cloneJsonObj(point);
	// }

	public function getPointByUID(uid:String):Point {
		final point = pointMap.get(uid);
		if (point == null)
			return null;
		return cloneJsonObj(point);
	}

	public function getAreaByUID(uid:String):Area {
		final area = areaMap.get(uid);
		if (area == null)
			return null;
		return cloneJsonObj(area);
	}

	public function getLayerByUID(uid:String):Layer {
		final layer = layerMap.get(uid);
		if (layer == null)
			return null;
		return cloneJsonObj(layer);
	}

	public function getLayerEquipmentCount(layer:Layer) {
		var count = 0;
		for (key => value in equipmentMap) {
			if (value.layers.indexOf(layer.uid) > -1) {
				count++;
			}
		}
		return count;
	}

	public function getLayerPointCount(layer:Layer) {
		var count = 0;
		for (key => value in pointMap) {
			if (value.layers.indexOf(layer.uid) > -1) {
				count++;
			}
		}
		return count;
	}

	public function cloneJsonObj(jsonObj:Dynamic):Dynamic {
		return Json.parse(Json.stringify(jsonObj));
	}

	function removeLayerInEquipments(uid:String) {
		for (key => equipment in equipmentMap) {
			for (index => layerUID in equipment.layers) {
				equipment.layers.remove(uid);
				// final layer = getLayerByUID(layerUID);
				// if (layer == null) {
				// 	equipment.layers.remove(layerUID);
				// }
			}
		}
	}

	function removeLayerInPoints(uid:String) {
		for (key => point in pointMap) {
			for (index => layerUID in point.layers) {
				point.layers.remove(uid);
				// final layer = getLayerByUID(layerUID);
				// if (layer == null) {
				// 	point.layers.remove(layerUID);
				// }
			}
		}
	}

	public function isRoomPage() {
		return lastSelectedPage == 0;
	}

	public function isEquipmentPage() {
		return lastSelectedPage == 1;
	}

	public function isPointPage() {
		return lastSelectedPage == 2;
	}

	public function isEquipmentFollowRoom(equip:Equipment) {
		if (equip.x == 0 && equip.y == 0) {
			return true;
		}
		return false;
	}

	public function isAreaReady(uid:String) {
		final area = areaMap.get(uid);
		if (area == null)
			return false;
		return area.bytes.length > 0;
	}

	public function clearAllEquipments() {
		for (key => value in roomMap) {
			value.equipments = [];
		}
		equipmentMap.clear();
		pointMap.clear();
		evt.dispatchEvent(new Event(ON_EQUIPMENT_CLEAR));
	}

	public function clearAll() {
		lastSelectedAreaUID = "";
		// lastSelectedLayerUID = "";
		lastSelectedRoomUID = "";
		lastSelectedPointUID = "";

		areaMap.clear();
		roomMap.clear();
		equipmentMap.clear();
		pointMap.clear();

		// reset layer
		// layerMap.clear();
		// for (index => value in ["空品", "空調", "微環境", "消防", "保全", "CCTV", "機電", "網路"]) {
		// 	final layer = generateLayer(value, value);
		// 	layer.color = Math.floor(Math.random() * 0xffffff);
		// 	addLayer(layer, false);
		// }

		evt.dispatchEvent(new Event(ON_CLEAR));
	}

	public function getJson() {
		final json = {
			areas: areaMap,
			rooms: roomMap,
			equipments: equipmentMap,
			points: pointMap,
			layers: layerMap,
			lastSelastSelectedPage: lastSelectedPage,
			lastSelectedAreaUID: lastSelectedAreaUID,
			lastSelectedRoomUID: lastSelectedRoomUID,
			lastSelectedEquipmentUID: lastSelectedEquipmentUID,
			lastSelectedPointUID: lastSelectedPointUID,
			// lastSelectedLayerUID: lastSelectedLayerUID,
			showNoLayer: showNoLayer,
		};
		return json;
	}

	public function generateEquipment(uid:String, name:String):Equipment {
		return {
			uid: uid,
			code: "",
			name: name,
			areaUID: "",
			roomUID: "",
			x: 0,
			y: 0,
			wx: 0,
			wy: 0,
			meshUID: "",
			points: [],
			// attachedPoints: [],
			layers: [],
			focus: false,
			followRoom: true,
		}
	}

	// public function generateAttachPoint(uid:String, name:String):AttachedPoint {
	// 	return {
	// 		uid: uid,
	// 		name: name,
	// 		equipmentUID: ""
	// 	};
	// }

	public function generatePoint(uid:String, name:String):Point {
		return {
			uid: uid,
			code: "",
			name: name,
			x: 0,
			y: 0,
			wx: 0,
			wy: 0,
			focus: false,
			areaUID: "",
			equipmentUID: "",
			layers: [],
			followEquipment: false,
		}
	}

	public function generateArea(uid:String, name:String):Area {
		return {
			uid: uid,
			code: "",
			name: name,
			floor: 1,
			width: 0,
			height: 0,
			bytes: "",
			rooms: [],
			isSVG: false,
			isPDF: false,
			isPNG: false
		};
	}

	public function generateRoom(uid:String, name:String):Room {
		return {
			uid: uid,
			code: "",
			name: name,
			areaUID: "",
			x: 0,
			y: 0,
			focus: false,
			equipments: [],
			rects: []
		}
	}

	public function generateRect(uid:String):Rect {
		return {
			uid: uid,
			width: 100,
			height: 100,
			color: 0x444444
		}
	}

	public function generateLayer(uid:String, name:String):Layer {
		return {
			uid: uid,
			name: name,
			visible: true,
			describe: "",
			color: 0,
		}
	}
}
