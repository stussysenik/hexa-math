package web;

import core.math.Verify;
import core.math.SolveResult;

class Api {
	public static function solve(prompt:String, onResult:SolveResult->Void, onError:String->Void):Void {
		try {
			final result = Verify.solveSteps(prompt);
			if (result != null) {
				onResult(result);
			} else {
				onError("Could not parse or solve: " + prompt);
			}
		} catch (e:Dynamic) {
			onError("Engine error: " + Std.string(e));
		}
	}
}
