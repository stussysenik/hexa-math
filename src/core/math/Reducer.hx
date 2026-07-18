package core.math;

class Reducer {
	public static function reduce(model:AppModel, intent:Intent):AppModel {
		return switch (intent) {
			case Submit(prompt):
				{prompt: prompt, status: Solving};
			case ReceiveResult(result):
				{prompt: model.prompt, status: Solved(result)};
			case Fail(message):
				{prompt: model.prompt, status: Error(message)};
			case Reset:
				{prompt: "", status: Idle};
		}
	}
}
