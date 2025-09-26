import js.Syntax;
import js.lib.Promise;

class TestPromise {
	public function new() {
		final p1 = Promise.resolve(3);
		final p2 = 123;
		final p3 = new Promise<Dynamic>((resolve:(v:Dynamic) -> Void, reject:(msg:Dynamic) -> Void) -> {
			Syntax.code("setTimeout")(reject, 3000, "add");
		});

        Promise.all([p1, p2, p3]).then((values)->{
            trace(values);
        });
	}
}
