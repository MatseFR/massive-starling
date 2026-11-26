package massive.animation.group;
import massive.animation.group.AnimObject;
import massive.animation.group.GroupAnimation;
import massive.display.Clip;
import massive.display.Img;
import massive.event.MassiveEventType;
import openfl.Vector;
import starling.animation.Transitions;

/**
 * ...
 * @author Matse
 */
abstract class GroupAnimationInOut extends GroupAnimation 
{
	public var charDelay:Float = 0.05;
	public var charDuration:Float = 0.1;
	public var isClips(default, null):Bool;
	
	private var _noDelay:Bool;
	private var _firstChar:Int;
	private var _lastChar:Int;
	private var _charTime:Float;
	
	private var _nextTriggered:Bool;
	
	public function new(id:String) 
	{
		super(id);
		
	}
	
	override public function clear():Void 
	{
		super.clear();
		
		this.charDelay = 0.05;
		this.charDuration = 0.1;
		
		this._nextTriggered = false;
	}
	
	#if flash
	public function init(imgs:Vector<Img>, isClips:Bool):Void
	#else
	public function init(imgs:Array<Img>, isClips:Bool):Void
	#end
	{
		this._imgs = imgs;
		this.isClips = isClips;
		this.numObjects = this._imgs.length;
		#if flash
		AnimObject.fromPoolVector(this.numObjects, this._animObjects);
		#else
		AnimObject.fromPoolArray(this.numObjects, this._animObjects);
		#end
		if (this._transition == null) this._transition = Transitions.getTransition(Transitions.LINEAR);
	}
	
	public function start(skipFirstDelay:Bool, startTime:Float = 0.0):Void
	{
		this.isComplete = false;
		this._noDelay = this.charDelay <= 0.0;
		this._firstChar = 0;
		this._charTime = startTime;
		
		if (this._noDelay)
		{
			this._lastChar = this.numObjects;
			triggerNext();
		}
		else
		{
			this._lastChar = skipFirstDelay ? 1 : 0;
		}
	}
	
	public function skip():Void
	{
		if (this.isClips)
		{
			for (i in 0...this.numObjects)
			{
				cast(this._imgs[i], Clip).animate = true;
			}
		}
	}
	
	public function advanceTime(time:Float):Void
	{
		if (this._lastChar < this.numObjects)
		{
			this._charTime += time;
			while (this._charTime > this.charDelay)
			{
				this._charTime -= this.charDelay;
				this._animObjects[this._lastChar].time = this._charTime;
				if (this.isClips) cast(this._imgs[this._lastChar], Clip).animate = true;
				if (++this._lastChar == this.numObjects)
				{
					triggerNext();
					break;
				}
			}
		}
	}
	
	private function triggerNext():Void
	{
		if (this._nextTriggered) return;
		dispatchEventWith(MassiveEventType.ANIMATION_NEXT, false, this._charTime);
		this._nextTriggered = true;
	}
	
	private function cloneTo(anim:GroupAnimationInOut):Void
	{
		anim.charDelay = this.charDelay;
		anim.charDuration = this.charDuration;
		anim._transitionID = this._transitionID;
		anim._transition = this._transition;
	}
	
	abstract public function clone():GroupAnimationInOut;
	
	override public function loadJson(json:Dynamic):Void
	{
		super.loadJson(json);
		
		if (json.charDelay != null) this.charDelay = json.charDelay;
		if (json.charDuration != null) this.charDuration = json.charDuration;
	}
	
}