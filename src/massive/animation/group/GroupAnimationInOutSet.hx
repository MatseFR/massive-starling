package massive.animation.group;

import massive.animation.MassiveAnimation;
import massive.animation.group.GroupAnimationInOut;
import massive.display.Img;
#if flash
import openfl.Vector;
#end
import massive.event.MassiveEventType;
import starling.animation.IAnimatable;
import starling.animation.Transitions;
import starling.events.Event;
import starling.events.EventDispatcher;

/**
 * ...
 * @author Matse
 */
class GroupAnimationInOutSet extends EventDispatcher implements IAnimatable
{
	private static var _POOL:Array<GroupAnimationInOutSet> = new Array<GroupAnimationInOutSet>();
	
	public static function fromPool():GroupAnimationInOutSet
	{
		return _POOL.length != 0 ? _POOL.pop() : new GroupAnimationInOutSet();
	}
	
	public var hasAnimation(get, never):Bool;
	public var isContinuous:Bool = true;
	public var numAnimations(get, never):Int;
	public var owner:Dynamic;
	public var timeScale:Float = 1.0;
	
	private function get_hasAnimation():Bool { return this._animations.length != 0; }
	
	private function get_numAnimations():Int { return this._animations.length; }
	
	private var _animations:Array<GroupAnimationInOut> = new Array<GroupAnimationInOut>();
	private var _animationsMap:Map<String, GroupAnimationInOut> = new Map<String, GroupAnimationInOut>();
	private var _numComplete:Int = 0;
	
	private var _nextTriggered:Bool;
	
	public function new() 
	{
		super();
		
	}
	
	public function clear():Void
	{
		this.isContinuous = true;
		this.owner = null;
		this.timeScale = 1.0;
		
		for (i in 0...this._animations.length)
		{
			this._animations[i].removeEventListeners();
			this._animations[i].pool();
		}
		this._animations.resize(0);
		this._animationsMap.clear();
		
		this._numComplete = 0;
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	public function add(animation:GroupAnimationInOut):Void
	{
		this._animations[this._animations.length] = animation;
		this._animationsMap.set(animation.id, animation);
		
		animation.addEventListener(Event.COMPLETE, animationComplete);
		animation.addEventListener(MassiveEventType.ANIMATION_NEXT, animationNext);
	}
	
	#if flash
	public function init(imgs:Vector<Img>, isClips:Bool):Void
	#else
	public function init(imgs:Array<Img>, isClips:Bool):Void
	#end
	{
		for (i in 0...this._animations.length)
		{
			this._animations[i].init(imgs, isClips);
		}
	}
	
	public function start(skipFirstDelay:Bool, startTime:Float = 0.0):Void
	{
		if (this._animations.length != 0)
		{
			this._numComplete = 0;
			this._nextTriggered = false;
			
			for (i in 0...this._animations.length)
			{
				this._animations[i].start(skipFirstDelay, startTime);
			}
		}
		else
		{
			dispatchEventWith(Event.COMPLETE);
		}
	}
	
	public function skip():Void
	{
		for (i in 0...this._animations.length)
		{
			if (!this._animations[i].isComplete) this._animations[i].skip();
		}
	}
	
	private function animationComplete(evt:Event):Void
	{
		++this._numComplete;
		if (this._numComplete == this._animations.length)
		{
			if (!this._nextTriggered)
			{
				dispatchEventWith(MassiveEventType.ANIMATION_NEXT, false, 0.0);
				this._nextTriggered = true;
			}
			dispatchEventWith(Event.COMPLETE);
		}
	}
	
	private function animationNext(evt:Event):Void
	{
		if (!this._nextTriggered)
		{
			dispatchEventWith(MassiveEventType.ANIMATION_NEXT, false, evt.data);
			this._nextTriggered = true;
		}
	}
	
	public function advanceTime(time:Float):Void
	{
		time *= this.timeScale;
		for (i in 0...this._animations.length)
		{
			if (!this._animations[i].isComplete) this._animations[i].advanceTime(time);
		}
	}
	
	public function clone(toGroup:GroupAnimationInOutSet = null):GroupAnimationInOutSet
	{
		if (toGroup == null) toGroup = fromPool();
		
		toGroup.isContinuous = this.isContinuous;
		for (i in 0...this._animations.length)
		{
			toGroup.add(this._animations[i].clone());
		}
		
		return toGroup;
	}
	
	public function fromJson(json:Dynamic):Void
	{
		if (json.continuous != null) this.isContinuous = json.continuous;
		
		var animData:Array<Dynamic> = json.anims;
		if (animData == null) return;
		
		var charDelay:Float = 0.0;
		var hasCharDelay:Bool = json.charDelay != null;
		if (hasCharDelay) charDelay = json.charDelay;
		
		var charDuration:Float = 0.0;
		var hasCharDuration:Bool = json.charDuration != null;
		if (hasCharDuration) charDuration = json.charDuration;
		
		var transition:Float->Float = null;
		var hasTransition:Bool = json.transition != null;
		if (hasTransition) transition = Transitions.getTransition(json.transition);
		
		var anim:GroupAnimationInOut;
		var node:Dynamic;
		var count:Int = animData.length;
		for (i in 0...count)
		{
			node = animData[i];
			anim = MassiveAnimation.getGroupAnimationInOut(node.id);
			if (hasCharDelay) anim.charDelay = charDelay;
			if (hasCharDuration) anim.charDuration = charDuration;
			if (hasTransition) anim.transition = transition;
			anim.loadJson(node);
			add(anim);
		}
	}
	
	public function loadJsonParams(json:Dynamic):Void
	{
		if (json.continuous != null) this.isContinuous = json.continuous;
		
		var anim:GroupAnimationInOut;
		var count:Int;
		
		var charDelay:Float = 0.0;
		var hasCharDelay:Bool = json.charDelay != null;
		if (hasCharDelay) charDelay = json.charDelay;
		
		var charDuration:Float = 0.0;
		var hasCharDuration:Bool = json.charDuration != null;
		if (hasCharDuration) charDuration = json.charDuration;
		
		var transition:Float->Float = null;
		var hasTransition:Bool = json.transition != null;
		if (hasTransition) transition = Transitions.getTransition(json.transition);
		
		if (hasCharDelay || hasCharDuration || hasTransition)
		{
			count = this._animations.length;
			for (i in 0...count)
			{
				anim = this._animations[i];
				if (hasCharDelay) anim.charDelay = charDelay;
				if (hasCharDuration) anim.charDuration = charDuration;
				if (hasTransition) anim.transition = transition;
			}
		}
		
		var animData:Array<Dynamic> = json.anims;
		if (animData == null) return;
		
		var node:Dynamic;
		count = animData.length;
		for (i in 0...count)
		{
			node = animData[i];
			anim = this._animationsMap.get(node.id);
			anim.loadJson(node);
		}
	}
	
}