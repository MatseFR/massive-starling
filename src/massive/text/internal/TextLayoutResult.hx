package massive.text.internal;
import massive.animation.Animator;
import massive.animation.group.GroupAnimationRepeatSet;
import massive.display.Clip;
import massive.display.Img;
import massive.display.MassiveDisplay;
#if flash
import openfl.Vector;
#end
import massive.event.MassiveEventType;
import massive.animation.group.GroupAnimationInOutSet;
import starling.events.Event;
import starling.events.EventDispatcher;
import starling.textures.Texture;

/**
 * ...
 * @author Matse
 */
class TextLayoutResult extends EventDispatcher
{
	private static var _POOL:Array<TextLayoutResult> = new Array<TextLayoutResult>();
	
	public static function fromPool():TextLayoutResult
	{
		if (_POOL.length != 0) return _POOL.pop();
		return new TextLayoutResult();
	}
	
	public var hasAnimation(get, never):Bool;
	public var hasAnimationIn(get, never):Bool;
	public var hasAnimationOut(get, never):Bool;
	public var isAnimationInComplete(default, null):Bool;
	public var isAnimationInRunning(default, null):Bool;
	public var isAnimationInStarted(default, null):Bool;
	public var isAnimationOutComplete(default, null):Bool;
	public var isAnimationOutRunning(default, null):Bool;
	public var isAnimationOutStarted(default, null):Bool;
	public var isAnimationRunning(default, null):Bool;
	public var numParts(get, never):Int;
	public var parts(default, null):Array<TextPartLayoutResult> = new Array<TextPartLayoutResult>();
	public var textSpeed(get, set):Float;
	
	private function get_hasAnimation():Bool { return this._animParts.length != 0; }
	
	private function get_hasAnimationIn():Bool { return this._animInParts.length != 0; }
	
	private function get_hasAnimationOut():Bool { return this._animOutParts.length != 0; }
	
	private inline function get_numParts():Int { return this.parts.length; }
	
	private var _textSpeed:Float = 1.0;
	private function get_textSpeed():Float { return this._textSpeed; }
	private function set_textSpeed(value:Float):Float
	{
		if (this._textSpeed == value) return value;
		
		for (i in 0...this.parts.length)
		{
			this.parts[i].textSpeed = value;
		}
		
		return this._textSpeed = value;
	}
	
	private var _animParts:Array<TextPartLayoutResult> = new Array<TextPartLayoutResult>();
	private var _animInParts:Array<TextPartLayoutResult> = new Array<TextPartLayoutResult>();
	private var _animOutParts:Array<TextPartLayoutResult> = new Array<TextPartLayoutResult>();
	
	private var _animRunning:Array<GroupAnimationRepeatSet> = new Array<GroupAnimationRepeatSet>();
	private var _animInRunning:Array<GroupAnimationInOutSet> = new Array<GroupAnimationInOutSet>();
	private var _animInRunningContinuous:Array<GroupAnimationInOutSet> = new Array<GroupAnimationInOutSet>();
	private var _animOutRunning:Array<GroupAnimationInOutSet> = new Array<GroupAnimationInOutSet>();
	private var _animOutRunningContinuous:Array<GroupAnimationInOutSet> = new Array<GroupAnimationInOutSet>();
	
	private var _numAnimInComplete:Int;
	private var _animInIndex:Int;
	private var _numAnimOutComplete:Int;
	private var _animOutIndex:Int;
	private var _animator:Animator;
	
	public function new() 
	{
		super();
	}
	
	public function clear():Void
	{
		stopAnimation();
		stopAnimationIn();
		stopAnimationOut();
		
		this.isAnimationInComplete = this.isAnimationInRunning = this.isAnimationInStarted = false;
		this.isAnimationOutComplete = this.isAnimationOutRunning = this.isAnimationOutStarted = false;
		this.isAnimationRunning = false;
		
		this._animator = null;
		this._textSpeed = 1.0;
		
		for (i in 0...this.parts.length)
		{
			this.parts[i].pool();
		}
		this.parts.resize(0);
		
		this._animParts.resize(0);
		this._animInParts.resize(0);
		this._animOutParts.resize(0);
	}
	
	public function pool():Void
	{
		clear();
		_POOL[_POOL.length] = this;
	}
	
	public function addPart(part:TextPartLayoutResult):Void
	{
		this.parts[this.parts.length] = part;
		if (part.animation.numAnimations != 0) this._animParts[this._animParts.length] = part;
		if (part.animationIn.numAnimations != 0) this._animInParts[this._animInParts.length] = part;
		if (part.animationOut.numAnimations != 0) this._animOutParts[this._animOutParts.length] = part;
	}
	
	public function getPartAt(index:Int):TextPartLayoutResult
	{
		return this.parts[index];
	}
	
	public function getPartLast():TextPartLayoutResult
	{
		if (this.parts.length == 0) return null;
		return this.parts[this.parts.length - 1];
	}
	
	public function removeLastPart():Void
	{
		this.parts.pop().pool();
	}
	
	public function skipAnimationInOut():Void
	{
		if (this.isAnimationInRunning) skipAnimationIn();
		if (this.isAnimationOutRunning) skipAnimationOut();
	}
	
	public function skipAnimation():Void
	{
		for (i in 0...this._animParts.length)
		{
			this._animParts[i].animation.skip();
		}
		
		stopAnimation();
	}
	
	public function playAnimation(animator:Animator):Void
	{
		if (this.isAnimationRunning) return;
		
		this._animator = animator;
		if (this._animParts.length == 0)
		{
			return;
		}
		
		for (i in 0...this._animParts.length)
		{
			animationStart(this._animParts[i].animation);
		}
	}
	
	private function animationStart(animation:GroupAnimationRepeatSet):Void
	{
		this.isAnimationRunning = true;
		this._animator.addAnimatable(animation);
		this._animRunning[this._animRunning.length] = animation;
		animation.addEventListener(Event.COMPLETE, animationComplete);
		animation.start();
	}
	
	private function animationComplete(evt:Event):Void
	{
		animationStop(cast evt.target);
	}
	
	private function animationStop(animation:GroupAnimationRepeatSet):Void
	{
		animation.removeEventListener(Event.COMPLETE, animationComplete);
		this._animator.removeAnimatable(animation);
		this._animRunning.splice(this._animRunning.indexOf(animation), 1);
		this.isAnimationRunning = this._animRunning.length != 0;
	}
	
	public function stopAnimation():Void
	{
		if (!this.isAnimationRunning) return;
		
		var i:Int = this._animRunning.length;
		while (i > 0)
		{
			animationStop(this._animRunning[--i]);
		}
	}
	
	public function skipAnimationIn():Void
	{
		for (i in 0...this._animInParts.length)
		{
			this._animInParts[i].animationIn.skip();
		}
		
		for (i in 0...this._animInRunning.length)
		{
			this._animInRunning[i].removeEventListener(Event.COMPLETE, animInCompleteNext);
			this._animator.removeAnimatable(this._animInRunning[i]);
		}
		
		for (i in 0...this._animInRunningContinuous.length)
		{
			this._animInRunningContinuous[i].removeEventListener(MassiveEventType.ANIMATION_NEXT, animInNext);
			this._animInRunningContinuous[i].removeEventListener(Event.COMPLETE, animInComplete);
			this._animator.removeAnimatable(this._animInRunningContinuous[i]);
		}
		
		this._animInRunning.resize(0);
		this._animInRunningContinuous.resize(0);
		
		animationInComplete();
	}
	
	public function playAnimationIn(animator:Animator):Void
	{
		if (this.isAnimationInRunning) return;
		
		this._animator = animator;
		
		if (this._animInParts.length == 0)
		{
			return;
		}
		
		this.isAnimationInStarted = true;
		this.isAnimationInRunning = true;
		
		this._animInIndex = -1;
		this._numAnimInComplete = 0;
		nextAnimIn();
	}
	
	public function stopAnimationIn():Void
	{
		if (!this.isAnimationInRunning || this.isAnimationInComplete) return;
		
		for (i in 0...this._animInRunning.length)
		{
			this._animInRunning[i].removeEventListener(Event.COMPLETE, animInCompleteNext);
			this._animator.removeAnimatable(this._animInRunning[i]);
		}
		
		for (i in 0...this._animInRunningContinuous.length)
		{
			this._animInRunningContinuous[i].removeEventListener(MassiveEventType.ANIMATION_NEXT, animInNext);
			this._animInRunningContinuous[i].removeEventListener(Event.COMPLETE, animInComplete);
			this._animator.removeAnimatable(this._animInRunningContinuous[i]);
		}
		
		this._animInRunning.resize(0);
		this._animInRunningContinuous.resize(0);
		
		this.isAnimationInRunning = false;
	}
	
	private function animationInComplete():Void
	{
		this.isAnimationInRunning = false;
		this.isAnimationInComplete = true;
		dispatchEventWith(MassiveEventType.ANIMATION_IN_COMPLETE);
	}
	
	private function nextAnimIn(startTime:Float = 0.0):Void
	{
		var part:TextPartLayoutResult;
		var nextPart:TextPartLayoutResult;
		
		++this._animInIndex;
		if (this._animInIndex < this._animInParts.length)
		{
			part = this._animInParts[this._animInIndex];
			if (this._animInIndex + 1 < this._animInParts.length)
			{
				nextPart = this._animInParts[this._animInIndex + 1];
			}
			else
			{
				nextPart = null;
			}
			
			if (nextPart != null && nextPart.animationIn.isContinuous)
			{
				part.animationIn.addEventListener(MassiveEventType.ANIMATION_NEXT, animInNext);
				part.animationIn.addEventListener(Event.COMPLETE, animInComplete);
				this._animInRunningContinuous[this._animInRunningContinuous.length] = part.animationIn;
			}
			else
			{
				part.animationIn.addEventListener(Event.COMPLETE, animInCompleteNext);
				this._animInRunning[this._animInRunning.length] = part.animationIn;
			}
			
			this._animator.addAnimatable(part.animationIn);
			//part.animationIn.start(this._animInIndex == 0, startTime);
			part.animationIn.start(false, startTime);
		}
	}
	
	private function animInNext(evt:Event):Void
	{
		var anim:GroupAnimationInOutSet = cast evt.target;
		anim.removeEventListener(MassiveEventType.ANIMATION_NEXT, animInNext);
		
		nextAnimIn(evt.data);
	}
	
	private function animInComplete(evt:Event):Void
	{
		var anim:GroupAnimationInOutSet = cast evt.target;
		anim.removeEventListener(Event.COMPLETE, animInComplete);
		
		this._animator.removeAnimatable(anim);
		
		this._numAnimInComplete++;
		
		var partResult:TextPartLayoutResult = cast anim.owner;
		if (partResult.animation.numAnimations != 0)
		{
			animationStart(partResult.animation);
		}
		
		var index:Int = this._animInRunningContinuous.indexOf(anim);
		this._animInRunningContinuous.splice(index, 1);
		
		if (this._numAnimInComplete == this._animInParts.length) animationInComplete();
	}
	
	private function animInCompleteNext(evt:Event):Void
	{
		var anim:GroupAnimationInOutSet = cast evt.target;
		anim.removeEventListener(Event.COMPLETE, animInCompleteNext);
		
		this._animator.removeAnimatable(anim);
		
		this._numAnimInComplete++;
		
		var partResult:TextPartLayoutResult = cast anim.owner;
		if (partResult.animation.numAnimations != 0)
		{
			animationStart(partResult.animation);
		}
		
		var index:Int = this._animInRunning.indexOf(anim);
		this._animInRunning.splice(index, 1);
		
		if (this._numAnimInComplete == this._animInParts.length)
		{
			animationInComplete();
		}
		else
		{
			nextAnimIn();
		}
	}
	
	public function skipAnimationOut():Void
	{
		if (!this.isAnimationOutRunning) return;
		
		for (i in 0...this._animOutRunning.length)
		{
			this._animOutRunning[i].removeEventListener(Event.COMPLETE, animOutCompleteNext);
			this._animator.removeAnimatable(this._animOutRunning[i]);
		}
		
		for (i in 0...this._animOutRunningContinuous.length)
		{
			this._animOutRunningContinuous[i].removeEventListener(MassiveEventType.ANIMATION_NEXT, animOutNext);
			this._animOutRunningContinuous[i].removeEventListener(Event.COMPLETE, animOutComplete);
			this._animator.removeAnimatable(this._animOutRunningContinuous[i]);
		}
		
		this._animOutRunning.resize(0);
		this._animOutRunningContinuous.resize(0);
		
		animationOutComplete();
	}
	
	public function playAnimationOut(animator:Animator):Void
	{
		if (this.isAnimationOutRunning) return;
		
		this._animator = animator;
		
		if (this._animOutParts.length == 0)
		{
			return;
		}
		
		this.isAnimationOutStarted = true;
		this.isAnimationOutRunning = true;
		
		this._animOutIndex = -1;
		this._numAnimOutComplete = 0;
		nextAnimOut();
	}
	
	public function stopAnimationOut():Void
	{
		if (!this.isAnimationOutRunning || this.isAnimationOutComplete) return;
		
		for (i in 0...this._animOutRunning.length)
		{
			this._animOutRunning[i].removeEventListener(Event.COMPLETE, animOutCompleteNext);
			this._animator.removeAnimatable(this._animOutRunning[i]);
		}
		
		for (i in 0...this._animOutRunningContinuous.length)
		{
			this._animOutRunningContinuous[i].removeEventListener(MassiveEventType.ANIMATION_NEXT, animOutNext);
			this._animOutRunningContinuous[i].removeEventListener(Event.COMPLETE, animOutComplete);
			this._animator.removeAnimatable(this._animOutRunningContinuous[i]);
		}
		
		this._animOutRunning.resize(0);
		this._animOutRunningContinuous.resize(0);
		
		this.isAnimationOutRunning = false;
	}
	
	private function animationOutComplete():Void
	{
		this.isAnimationOutRunning = false;
		this.isAnimationOutComplete = true;
		dispatchEventWith(MassiveEventType.ANIMATION_OUT_COMPLETE);
	}
	
	private function nextAnimOut(startTime:Float = 0.0):Void
	{
		var part:TextPartLayoutResult;
		var nextPart:TextPartLayoutResult;
		
		++this._animOutIndex;
		if (this._animOutIndex < this._animOutParts.length)
		{
			part = this._animOutParts[this._animOutIndex];
			if (this._animOutIndex + 1 < this._animOutParts.length)
			{
				nextPart = this._animOutParts[this._animOutIndex + 1];
			}
			else
			{
				nextPart = null;
			}
			
			if (nextPart != null && nextPart.animationOut.isContinuous)
			{
				part.animationOut.addEventListener(MassiveEventType.ANIMATION_NEXT, animOutNext);
				part.animationOut.addEventListener(Event.COMPLETE, animOutComplete);
				this._animOutRunningContinuous[this._animOutRunningContinuous.length] = part.animationOut;
			}
			else
			{
				part.animationOut.addEventListener(Event.COMPLETE, animOutCompleteNext);
				this._animOutRunning[this._animOutRunning.length] = part.animationOut;
			}
			
			this._animator.addAnimatable(part.animationOut);
			part.animationOut.start(false, startTime);
		}
	}
	
	private function animOutNext(evt:Event):Void
	{
		var anim:GroupAnimationInOutSet = cast evt.target;
		anim.removeEventListener(MassiveEventType.ANIMATION_NEXT, animOutNext);
		
		nextAnimOut(evt.data);
	}
	
	private function animOutComplete(evt:Event):Void
	{
		var anim:GroupAnimationInOutSet = cast evt.target;
		anim.removeEventListener(Event.COMPLETE, animOutComplete);
		
		this._animator.removeAnimatable(anim);
		
		var index:Int = this._animOutRunningContinuous.indexOf(anim);
		this._animOutRunningContinuous.splice(index, 1);
		
		this._numAnimOutComplete++;
		if (this._numAnimOutComplete == this._animOutParts.length) animationOutComplete();
	}
	
	private function animOutCompleteNext(evt:Event):Void
	{
		var anim:GroupAnimationInOutSet = cast evt.target;
		anim.removeEventListener(Event.COMPLETE, animOutCompleteNext);
		
		this._animator.removeAnimatable(anim);
		
		var index:Int = this._animOutRunning.indexOf(anim);
		this._animOutRunning.splice(index, 1);
		
		this._numAnimOutComplete++;
		if (this._numAnimOutComplete == this._animOutParts.length)
		{
			animationOutComplete();
		}
		else
		{
			nextAnimOut();
		}
	}
	
	#if flash
	public function getImages(display:MassiveDisplay, datas:Vector<Img>, imgStorage:Vector<Img>, clipStorage:Vector<Clip>, addedTextures:Vector<Texture>, animationEnabled:Bool):Void
	#else
	public function getImages(display:MassiveDisplay, datas:Array<Img>, imgStorage:Array<Img>, clipStorage:Array<Clip>, addedTextures:Array<Texture>, animationEnabled:Bool):Void
	#end
	{
		for (i in 0...this.parts.length)
		{
			this.parts[i].getImages(display, datas, imgStorage, clipStorage, addedTextures, animationEnabled);
		}
	}
	
}