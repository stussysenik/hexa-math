package web;

import js.html.Element;
import core.math.AppModel;
import core.math.SolveStatus;
import core.math.Intent;
import core.math.Reducer;

class App {
	var model:AppModel;
	final renderer:Renderer;

	public function new(mount:Element) {
		model = {prompt: "", status: Idle};
		renderer = new Renderer(mount, dispatch);
		renderer.update(model);
	}

	function dispatch(intent:Intent):Void {
		model = Reducer.reduce(model, intent);
		renderer.update(model);

		switch (intent) {
			case Submit(prompt):
				Api.solve(prompt,
					result -> dispatch(ReceiveResult(result)),
					msg -> dispatch(Fail(msg))
				);
			case _:
		}
	}
}
