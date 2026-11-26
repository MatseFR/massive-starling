package massive.animation.group;
import massive.animation.group.AnimObject;
import massive.animation.group.GroupAnimation;
import massive.display.Img;
#if flash
import openfl.Vector;
#end
import starling.animation.Transitions;

/**
 * ...
 * @author Matse
 */
abstract class GroupAnimationRepeat extends GroupAnimation 
{
	public var delay:Float = 0.0;
	public var duration:Float = 0.5;
	public var durationReverse:Float = 0.5;
	public var numRepeats:Int = 0;
	public var repeatDelay:Float = 0.0;
	public var reverse:Bool;
	public var reverseDelay:Float = 0.0;
	public var transitionReverse(get, set):Float->Float;
	public var transitionReverseID(get, set):String;
	
	private var _transitionReverse:Float->Float;
	public function get_transitionReverse():Float->Float { return this._transitionReverse; }
	public function set_transitionReverse(value:Float->Float):Float->Float
	{
		if (this._transitionReverse == value) return value;
		this._transitionReverseID = null;
		return this._transitionReverse = value;
	}
	
	private var _transitionReverseID:String;
	private function get_transitionReverseID():String { return this._transitionReverseID; }
	private function set_transitionReverseID(value:String):String
	{
		if (this._transitionReverseID == value) return value;
		if (value == null)
		{
			this._transitionReverse = null;
		}
		else
		{
			this._transitionReverse = Transitions.getTransition(value);
		}
		return this._transitionReverseID = value;
	}
	
	public function new(id:String) 
	{
		super(id);
		
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.duration = this.durationReverse = 0.5;
		this.numRepeats = 0;
		this.reverse = false;
		this.delay = this.repeatDelay = this.reverseDelay = 0.0;
		
		this._transitionReverse = null;
		this._transitionReverseID = null;
	}
	
	#if flash
	public function init(imgs:Vector<Img>):Void
	#else
	public function init(imgs:Array<Img>):Void
	#end
	{
		this._imgs = imgs;
		this.numObjects = this._imgs.length;
		#if flash
		AnimObject.fromPoolVector(this.numObjects, this._animObjects);
		#else
		AnimObject.fromPoolArray(this.numObjects, this._animObjects);
		#end
		
		if (this._transition == null) this._transition = Transitions.getTransition(Transitions.LINEAR);
		if (this._transitionReverse == null) this._transitionReverse = this._transition;
	}
	
	public function start(startTime:Float = 0.0):Void
	{
		
	}
	
	abstract public function clone():GroupAnimationRepeat;
	
	private function cloneTo(anim:GroupAnimationRepeat):Void
	{
		anim.delay = this.delay;
		anim.duration = this.duration;
		anim.durationReverse = this.durationReverse;
		anim.numRepeats = this.numRepeats;
		anim.repeatDelay = this.repeatDelay;
		anim.reverse = this.reverse;
		anim.reverseDelay = this.reverseDelay;
		anim._transitionID = this._transitionID;
		anim._transition = this._transition;
		anim._transitionReverseID = this._transitionReverseID;
		anim._transitionReverse = this._transitionReverse;
	}
	
	override public function loadJson(json:Dynamic):Void
	{
		super.loadJson(json);
		
		if (json.delay != null) this.delay = json.delay;
		if (json.duration != null) this.duration = json.duration;
		if (json.durationReverse != null)
		{
			this.durationReverse = json.durationReverse;
		}
		else
		{
			this.durationReverse = this.duration;
		}
		if (json.numRepeats != null) this.numRepeats = json.numRepeats;
		if (json.repeatDelay != null) this.repeatDelay = json.repeatDelay;
		if (json.reverse != null) this.reverse = json.reverse;
		if (json.reverseDelay != null) this.reverseDelay = json.reverseDelay;
		if (json.transitionReverse != null) this.transitionReverseID = json.transitionReverse;
	}
	
}