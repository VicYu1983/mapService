package pejsImporter;

import Define.Area;
import haxe.Json;

@:expose
class Importer {
	private static final instance = new Importer();

	private function new() {}

	private var context:Dynamic;

	public static function getInstance() {
		return instance;
	}

	public function parseString(dataString:String) {
		try {
			context = Json.parse(dataString);
		} catch (e) {
			trace("Error parsing JSON: " + e);
		}
	}

	public function setContext(context) {
		this.context = context;
	}

	public function getAreas():Dynamic {
		if (context == null)
			return [];
		return context.uiModel.areas.h;
	}

	public function getLayers():Dynamic {
		if (context == null)
			return [];
		return context.uiModel.layers.h;
	}

	public function getRooms():Dynamic {
		if (context == null)
			return [];
		return context.uiModel.rooms.h;
	}

	public function getEquipments():Dynamic {
		if (context == null)
			return [];
		return context.uiModel.equipments.h;
	}

	public function getPoints():Dynamic {
		if (context == null)
			return [];
		return context.uiModel.points.h;
	}

	public function getAreaRooms(area:Area) {
		final rooms = getRooms();
		final resultRooms = [];
		for (roomUID in area.rooms) {
			final room = Reflect.field(rooms, roomUID);
			if (room == null)
				continue;
			resultRooms.push(room);
		}
		return resultRooms;
	}
}
