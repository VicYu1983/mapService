typedef Point = {
	uid:String,
	code:String,
	name:String,
	x:Int,
	y:Int,
	wx:Int,
	wy:Int,
	focus:Bool,
	areaUID:String,
	equipmentUID:String,
	layers:Array<String>,
	followEquipment:Bool,
}

typedef Equipment = {
	uid:String,
	code:String,
	name:String,
	areaUID:String,
	roomUID:String,
	x:Int,
	y:Int,
	wx:Int,
	wy:Int,
	meshUID:String,
	points:Array<String>,
	layers:Array<String>,
	followRoom:Bool,
	focus:Bool,
}

typedef Room = {
	uid:String,
	code:String,
	name:String,
	areaUID:String,
	x:Int,
	y:Int,
	focus:Bool,
	equipments:Array<String>,
	rects:Array<String>
}

typedef Area = {
	uid:String,
	code:String,
	name:String,
	width:Int,
	height:Int,
	floor:Int,
	bytes:String,
	rooms:Array<String>,
	isSVG:Bool,
	isPDF:Bool,
	isPNG:Bool,
}

typedef Rect = {
	uid:String,
	color:Int,
	width:Int,
	height:Int
}

typedef Layer = {
	uid:String,
	name:String,
	visible:Bool,
	describe:String,
	color:Int,
}

typedef EditPointsMode = {
	batchMode:Bool,
	addPoints:Map<String, Point>,
	removePoints:Map<String, Point>,
	editPoints:Map<String, Point>,
	oldEditPoints:Map<String, Point>,
};