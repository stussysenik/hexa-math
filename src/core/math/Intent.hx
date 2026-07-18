package core.math;

enum Intent {
	Submit(prompt:String);
	ReceiveResult(result:SolveResult);
	Fail(message:String);
	Reset;
}
