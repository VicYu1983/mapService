package utils;

import interfaces.IEventTarget;
import js.html.Event;
import js.html.EventTarget;
import js.html.FormData;
import js.html.Blob;
import haxe.Json;
import js.html.XMLHttpRequest;
import js.lib.Promise;

typedef Feedback = {
	success:Bool,
	statusCode:Int,
	message:String,
	data:Dynamic
}

class Server implements IEventTarget{
	public static final ON_REQUEST_SUCCESS = "ON_REQUEST_SUCCESS";
	public static final ON_REQUEST_FAILED = "ON_REQUEST_FAILED";
	public static final ON_REQUEST_START = "ON_REQUEST_START";
	public static final ON_REQUEST_CONNECT_FAILED = "ON_REQUEST_CONNECT_FAILED";

	private static var instance:Server;

	private final host = "http://192.168.0.3:8090";

	public final evt = new EventTarget();

	public static function getInstance():Server {
		if (instance == null) {
			instance = new Server();
		}
		return instance;
	}

	private function new() {}

	function parseFeedback(dataString):Feedback {
		final data = Json.parse(dataString);
		return data;
	}

	function request(method:String, url:String, data:Dynamic = null):Promise<Dynamic> {
		return new Promise((resolve, reject) -> {
			var xhr = new XMLHttpRequest();

			xhr.addEventListener("readystatechange", function() {
				if (xhr.readyState == 4 && xhr.status == 200) {
					final feedback = parseFeedback(xhr.responseText);
					if (feedback.statusCode == 200) {
						evt.dispatchEvent(new Event(ON_REQUEST_SUCCESS));
						resolve(feedback.data);
					} else {
						evt.dispatchEvent(new Event(ON_REQUEST_FAILED));
						reject(feedback.message);
					}
				}
			});

			xhr.addEventListener("error", function() {
				evt.dispatchEvent(new Event(ON_REQUEST_CONNECT_FAILED));
				reject("Network error");
			});

			xhr.open(method, host + url);

			xhr.send(data);

			evt.dispatchEvent(new Event(ON_REQUEST_START));
		});
	}

	public function getFileList():Promise<Dynamic> {
		return request("GET", "/api/file");
	}

	public function saveNewFile(name:String, file:Blob):Promise<Dynamic> {
		var data = new FormData();
		data.append("name", name);
		data.append("file", file);
		return request("POST", "/api/file/upload", data);
	}

	public function saveFile(uid:String, name:String, file:Blob):Promise<Dynamic> {
		var data = new FormData();
		data.append("id", uid);
		data.append("name", name);
		data.append("file", file);
		return request("POST", "/api/file/upload", data);
	}

	public function loadFile(uid:String):Promise<Dynamic> {
		return request("GET", "/api/file/" + uid);
	}
}
