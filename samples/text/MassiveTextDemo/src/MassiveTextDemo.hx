package;

import feathers.data.ArrayCollection;
import feathers.layout.AutoSizeMode;
import inputAction.InputAction;
import inputAction.controllers.KeyAction;
import inputAction.events.InputActionEvent;
import massive.animation.Animation;
import massive.animation.MassiveAnimation;
import massive.animation.group.GroupAnimationInOutSet;
import massive.animation.group.inout.FadeIn;
import massive.animation.group.inout.FadeOut;
import massive.animation.group.inout.ScaleIn;
import massive.animation.group.inout.ScaleOut;
import massive.animation.group.inout.VisibilityIn;
import massive.animation.group.inout.VisibilityOut;
import massive.animation.group.inout.XMoveIn;
import massive.animation.group.inout.XMoveOut;
import massive.animation.group.inout.YMoveIn;
import massive.animation.group.inout.YMoveOut;
import massive.animation.group.repeat.Color;
import massive.animation.group.repeat.ColorCycle;
import massive.animation.group.repeat.ColorOffset;
import massive.animation.group.repeat.ColorOffsetCycle;
import massive.animation.group.repeat.Rotation;
import massive.animation.group.repeat.Scale;
import massive.animation.group.repeat.ScaleX;
import massive.animation.group.repeat.ScaleY;
import massive.animation.group.repeat.Shake;
import massive.animation.group.repeat.ShakeGroup;
import massive.animation.group.repeat.SkewX;
import massive.animation.group.repeat.SkewY;
import massive.animation.group.repeat.YMove;
import massive.core.Massive;
import massive.data.Frame;
import massive.display.ImgContainer;
import massive.display.MassiveDisplay;
import massive.display.color.ColorMode;
import massive.display.color.ColorOffsetMode;
import massive.display.render.RenderMode;
import massive.text.MassiveFont;
import massive.text.MassiveText;
import massive.text.Text;
import massive.text.TextAlign;
import massive.text.TextField;
import massive.text.TextFormat;
import massive.text.TextOptions;
import massive.text.internal.TextLayoutResult;
import massive.text.lang.LangRules;
import massive.text.lang.LatinDefaultRules;
import massive.util.AnimUtils;
import openfl.Assets;
import openfl.Vector;
import openfl.ui.Keyboard;
import starling.assets.AssetManager;
import starling.core.Starling;
import starling.display.BlendMode;
import starling.events.Event;
import starling.textures.Texture;
import starling.textures.TextureSmoothing;
import starling.utils.Align;
import valedit.ExposedCollection;
import valedit.value.ExposedFloatDrag;
import valedit.value.ExposedSelect;
import valeditor.ValEditor;
import valeditor.data.Data;
import valeditor.editor.base.ValEditorSimpleStarling;
import valeditor.input.InputActionID;
import valeditor.ui.feathers.data.MenuItem;
import valeditor.ui.feathers.view.SimpleEditViewToggleGroups;

/**
 * ...
 * @author Matse
 */
class MassiveTextDemo extends ValEditorSimpleStarling 
{
	private var _display:MassiveDisplay;
	private var _displayCollection:ExposedCollection;
	private var _container:ImgContainer;
	private var _font:MassiveFont;
	private var _format:TextFormat;
	private var _options:TextOptions;
	private var _langRules:LangRules;
	
	private var _tf:TextField;
	private var _tfCollection:ExposedCollection;
	private var _text:Text;
	private var _result:TextLayoutResult;
	
	private var _assetManager:AssetManager;
	
	private var _autoCenter:Bool = true;
	private var _autoFill:Bool = true;
	
	private var _texts:Map<String, TextSample> = new Map<String, TextSample>();
	
	// edit menu
	private var _editMenuCollection:ArrayCollection<MenuItem>;
	private var _undoItem:MenuItem;
	private var _redoItem:MenuItem;
	
	// options menu
	private var _optionsMenuCollection:ArrayCollection<MenuItem>;
	private var _uiSkinItem:MenuItem;
	private var _autoFillItem:MenuItem;
	private var _autoCenterItem:MenuItem;
	private var _centerItem:MenuItem;
	
	// text menu
	private var _textMenuCollection:ArrayCollection<MenuItem>;
	private var _loremIpsumItem:MenuItem;
	private var _englishItem:MenuItem;
	private var _imgAndClipItem:MenuItem;
	private var _multiSizeItem:MenuItem;
	private var _testItem:MenuItem;

	public function new() 
	{
		super();
	}
	
	override function exposeData():Void 
	{
		Data.exposeMassive();
		Data.exposeStarling();
	}
	
	override public function start():Void 
	{
		this.editView = new SimpleEditViewToggleGroups();
		this.editView.autoSizeMode = AutoSizeMode.STAGE;
		
		super.start();
	}
	
	override function ready():Void 
	{
		super.ready();
		
		// edit menu
		this._undoItem = new MenuItem("undo", "Undo", false, "Ctrl+Z");
		this._redoItem = new MenuItem("redo", "Redo", false, "Ctrl+Y");
		this._editMenuCollection = new ArrayCollection<MenuItem>([
			this._undoItem,
			this._redoItem
		]);
		this.editView.addMenu("edit", "Edit", onEditMenuCallback, onEditMenuOpen, this._editMenuCollection);
		
		// options menu
		this._uiSkinItem = new MenuItem("ui_skin", "", true);
		this._autoFillItem = new MenuItem("auto_fill", "Auto fill enabled", true);
		this._autoCenterItem = new MenuItem("auto_center", "Auto center enabled", true);
		this._centerItem = new MenuItem("center", "Center", true);
		this._optionsMenuCollection = new ArrayCollection<MenuItem>([
			this._uiSkinItem,
			this._autoFillItem,
			this._autoCenterItem,
			this._centerItem
		]);
		this.editView.addMenu("options", "Options", onOptionsMenuCallback, onOptionsMenuOpen, this._optionsMenuCollection);
		
		// text menu
		this._loremIpsumItem = new MenuItem("lorem_ipsum", "Lorem ipsum");
		this._englishItem = new MenuItem("english", "English");
		this._imgAndClipItem = new MenuItem("img_and_clip", "Img and Clip");
		this._multiSizeItem = new MenuItem("multi_size", "Multi size");
		this._testItem = new MenuItem("test", "Test");
		this._textMenuCollection = new ArrayCollection<MenuItem>([
			this._loremIpsumItem,
			this._englishItem,
			this._imgAndClipItem,
			this._multiSizeItem,
			//this._testItem
		]);
		this.editView.addMenu("text", "Text", onTextMenuCallback, null, this._textMenuCollection);
		
		cast(this.editView, SimpleEditViewToggleGroups).addToggleGroup("MassiveDisplay", "DISPLAY", false);
		cast(this.editView, SimpleEditViewToggleGroups).addToggleGroup("TextField", "TEXTFIELD", true);
		cast(this.editView, SimpleEditViewToggleGroups).rightContainer.maxWidth = 600;
		cast(this.editView, SimpleEditViewToggleGroups).rightContainer.width = 450;
		
		this._assetManager = new AssetManager();
		this._assetManager.enqueue([
			Assets.getPath("font/arial/arial_16.fnt"),
			Assets.getPath("font/arial/arial_16.png"),
			Assets.getPath("font/arial/arial_16_bold.fnt"),
			Assets.getPath("font/arial/arial_16_bold.png"),
			Assets.getPath("font/arial/arial_16_italic.fnt"),
			Assets.getPath("font/arial/arial_16_italic.png"),
			Assets.getPath("font/arial/arial_16_outline_2px.fnt"),
			Assets.getPath("font/arial/arial_16_outline_2px.png"),
			
			Assets.getPath("font/arial/arial_20.fnt"),
			Assets.getPath("font/arial/arial_20.png"),
			Assets.getPath("font/arial/arial_20_bold.fnt"),
			Assets.getPath("font/arial/arial_20_bold.png"),
			Assets.getPath("font/arial/arial_20_italic.fnt"),
			Assets.getPath("font/arial/arial_20_italic.png"),
			Assets.getPath("font/arial/arial_20_outline_2px.fnt"),
			Assets.getPath("font/arial/arial_20_outline_2px.png"),
			
			Assets.getPath("font/arial/arial_24.fnt"),
			Assets.getPath("font/arial/arial_24.png"),
			Assets.getPath("font/arial/arial_24_bold.fnt"),
			Assets.getPath("font/arial/arial_24_bold.png"),
			Assets.getPath("font/arial/arial_24_italic.fnt"),
			Assets.getPath("font/arial/arial_24_italic.png"),
			Assets.getPath("font/arial/arial_24_outline_2px.fnt"),
			Assets.getPath("font/arial/arial_24_outline_2px.png"),
			
			Assets.getPath("img/xbox.xml"),
			Assets.getPath("img/xbox.png")
		]);
		this._assetManager.loadQueue(assetsLoaded);
	}
	
	private function assetsLoaded():Void
	{
		initInputActions();
		
		Massive.init();
		
		this._display = new MassiveDisplay();
		this._display.colorOffsetMode = ColorOffsetMode.DISPLAY_AND_OBJECT;
		addChild(this._display);
		
		var font:MassiveFont;
		
		font = new MassiveFont("arial 16");
		font.createFontStyle("regular", this._assetManager.getTexture("arial_16"), this._assetManager.getXml("arial_16"));
		font.createFontStyle("bold", this._assetManager.getTexture("arial_16_bold"), this._assetManager.getXml("arial_16_bold"));
		font.createFontStyle("italic", this._assetManager.getTexture("arial_16_italic"), this._assetManager.getXml("arial_16_italic"));
		font.createFontStyle("outline", this._assetManager.getTexture("arial_16_outline_2px"), this._assetManager.getXml("arial_16_outline_2px"));
		MassiveText.registerFont(font);
		
		font = new MassiveFont("arial 20");
		font.createFontStyle("regular", this._assetManager.getTexture("arial_20"), this._assetManager.getXml("arial_20"));
		font.createFontStyle("bold", this._assetManager.getTexture("arial_20_bold"), this._assetManager.getXml("arial_20_bold"));
		font.createFontStyle("italic", this._assetManager.getTexture("arial_20_italic"), this._assetManager.getXml("arial_20_italic"));
		font.createFontStyle("outline", this._assetManager.getTexture("arial_20_outline_2px"), this._assetManager.getXml("arial_20_outline_2px"));
		MassiveText.registerFont(font);
		
		font = new MassiveFont("arial 24");
		font.createFontStyle("regular", this._assetManager.getTexture("arial_24"), this._assetManager.getXml("arial_24"), Align.CENTER, Align.CENTER, TextureSmoothing.BILINEAR);
		font.createFontStyle("bold", this._assetManager.getTexture("arial_24_bold"), this._assetManager.getXml("arial_24_bold"), Align.CENTER, Align.CENTER, TextureSmoothing.BILINEAR);
		font.createFontStyle("italic", this._assetManager.getTexture("arial_24_italic"), this._assetManager.getXml("arial_24_italic"), Align.CENTER, Align.CENTER, TextureSmoothing.BILINEAR);
		font.createFontStyle("outline", this._assetManager.getTexture("arial_24_outline_2px"), this._assetManager.getXml("arial_24_outline_2px"), Align.CENTER, Align.CENTER, TextureSmoothing.BILINEAR);
		MassiveText.registerFont(font);
		
		this._format = new TextFormat(font.name, "regular", 0.0, 0xffffff);
		this._format.restrictImgHeightOverflow = 8.0;
		
		this._options = new TextOptions(TextAlign.JUSTIFY);
		this._options.padding = 60;
		this._options.wordWrap = true;
		
		this._langRules = new LatinDefaultRules();
		MassiveText.defaultLangRules = this._langRules;
		
		var frame:Frame;
		var texture:Texture;
		
		texture = this._assetManager.getTexture("controller_xbox360");
		frame = Frame.fromTextureWithAlign(texture, Align.CENTER, Align.CENTER);
		MassiveText.frames.add("controller_xbox360", frame);
		texture = this._assetManager.getTexture("xbox_button_color_y");
		frame = Frame.fromTextureWithAlign(texture, Align.CENTER, Align.CENTER);
		MassiveText.frames.add("xbox_button_color_y", frame);
		texture = this._assetManager.getTexture("xbox_button_color_a");
		frame = Frame.fromTextureWithAlign(texture, Align.CENTER, Align.CENTER);
		MassiveText.frames.add("xbox_button_color_a", frame);
		
		var animation:Animation;
		#if flash
		var frames:Vector<Frame> = new Vector<Frame>();
		#else
		var frames:Array<Frame> = new Array<Frame>();
		#end
		
		frame = Frame.fromTextureWithAlign(this._assetManager.getTexture("xbox_dpad"), Align.CENTER, Align.CENTER);
		var upFrame:Frame = Frame.fromTextureWithAlign(this._assetManager.getTexture("xbox_dpad_up"), Align.CENTER, Align.CENTER);
		var downFrame:Frame = Frame.fromTextureWithAlign(this._assetManager.getTexture("xbox_dpad_down"), Align.CENTER, Align.CENTER);
		var leftFrame:Frame = Frame.fromTextureWithAlign(this._assetManager.getTexture("xbox_dpad_left"), Align.CENTER, Align.CENTER);
		var rightFrame:Frame = Frame.fromTextureWithAlign(this._assetManager.getTexture("xbox_dpad_right"), Align.CENTER, Align.CENTER);
		
		frames[frames.length] = frame;
		frames[frames.length] = upFrame;
		frames[frames.length] = frame;
		frames[frames.length] = upFrame;
		frames[frames.length] = frame;
		frames[frames.length] = downFrame;
		frames[frames.length] = frame;
		frames[frames.length] = downFrame;
		frames[frames.length] = frame;
		frames[frames.length] = leftFrame;
		frames[frames.length] = frame;
		frames[frames.length] = rightFrame;
		frames[frames.length] = frame;
		frames[frames.length] = leftFrame;
		frames[frames.length] = frame;
		frames[frames.length] = rightFrame;
		frames[frames.length] = frame;
		frames[frames.length] = frame;
		frames[frames.length] = frame;
		frames[frames.length] = frame;
		
		animation = AnimUtils.createAnimation(frames, 5);
		animation.id = "dpad";
		animation.loop = true;
		MassiveAnimation.animations.add(animation);
		
		MassiveAnimation.registerGroupAnimationInOutFactory("fadeIn", FadeIn.fromPool);
		MassiveAnimation.registerGroupAnimationInOutFactory("scaleIn", ScaleIn.fromPool);
		MassiveAnimation.registerGroupAnimationInOutFactory("visibilityIn", VisibilityIn.fromPool);
		MassiveAnimation.registerGroupAnimationInOutFactory("xMoveIn", XMoveIn.fromPool);
		MassiveAnimation.registerGroupAnimationInOutFactory("yMoveIn", YMoveIn.fromPool);
		
		MassiveAnimation.registerGroupAnimationInOutFactory("fadeOut", FadeOut.fromPool);
		MassiveAnimation.registerGroupAnimationInOutFactory("scaleOut", ScaleOut.fromPool);
		MassiveAnimation.registerGroupAnimationInOutFactory("visibilityOut", VisibilityOut.fromPool);
		MassiveAnimation.registerGroupAnimationInOutFactory("xMoveOut", XMoveOut.fromPool);
		MassiveAnimation.registerGroupAnimationInOutFactory("yMoveOut", YMoveOut.fromPool);
		
		MassiveAnimation.registerGroupAnimationRepeatFactory("color", Color.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("colorCycle", ColorCycle.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("colorOffset", ColorOffset.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("colorOffsetCycle", ColorOffsetCycle.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("rotation", Rotation.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("scale", Scale.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("scaleX", ScaleX.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("scaleY", ScaleY.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("shake", Shake.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("shakeGroup", ShakeGroup.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("skewX", SkewX.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("skewY", SkewY.fromPool);
		MassiveAnimation.registerGroupAnimationRepeatFactory("yMove", YMove.fromPool);
		
		var sample:TextSample;
		var str:String;
		str = '!{"animIn":{"charDelay":0.0, "transition":"easeOutBack", "anims":[{"id":"scaleIn", "charDuration":0.5}]}, "animOut":{"charDelay":0.0, "transition":"easeInBack", "anims":[{"id":"scaleOut", "charDuration":0.5}]}}!';
		str += 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.';
		str += "\n\nSed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium, totam rem aperiam, eaque ipsa quae ab illo inventore veritatis et quasi architecto beatae vitae dicta sunt explicabo. Nemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit, sed quia consequuntur magni dolores eos qui ratione voluptatem sequi nesciunt. Neque porro quisquam est, qui dolorem ipsum quia dolor sit amet, consectetur, adipisci velit, sed quia non numquam eius modi tempora incidunt ut labore et dolore magnam aliquam quaerat voluptatem. Ut enim ad minima veniam, quis nostrum exercitationem ullam corporis suscipit laboriosam, nisi ut aliquid ex ea commodi consequatur? Quis autem vel eum iure reprehenderit qui in ea voluptate velit esse quam nihil molestiae consequatur, vel illum qui dolorem eum fugiat quo voluptas nulla pariatur?";
		sample = new TextSample(str, true);
		this._texts.set("lorem_ipsum", sample);
		
		str = '!{"animIn":{"anims":[{"id":"fadeIn", "charDelay":0.00025, "charDuration":0.5}]}, "animOut":{"anims":[{"id":"fadeOut", "charDelay":0.00025, "charDuration":0.5}]}}!';
		str += 'But I must explain to you how all this mistaken idea of denouncing pleasure and praising pain was born and I will give you a complete account of the system, and expound the actual teachings of the great explorer of the truth, the master-builder of human happiness. No one rejects, dislikes, or avoids pleasure itself, because it is pleasure, but because those who do not know how to pursue pleasure rationally encounter consequences that are extremely painful. Nor again is there anyone who loves or pursues or desires to obtain pain of itself, because it is pain, but because occasionally circumstances occur in which toil and pain can procure him some great pleasure. To take a trivial example, which of us ever undertakes laborious physical exercise, except to obtain some advantage from it? But who has any right to find fault with a man who chooses to enjoy a pleasure that has no annoying consequences, or one who avoids a pain that produces no resultant pleasure?';
		str += "\n\nOn the other hand, we denounce with righteous indignation and dislike men who are so beguiled and demoralized by the charms of pleasure of the moment, so blinded by desire, that they cannot foresee the pain and trouble that are bound to ensue; and equal blame belongs to those who fail in their duty through weakness of will, which is the same as saying through shrinking from toil and pain. These cases are perfectly simple and easy to distinguish. In a free hour, when our power of choice is untrammelled and when nothing prevents our being able to do what we like best, every pleasure is to be welcomed and every pain avoided. But in certain circumstances and owing to the claims of duty or the obligations of business it will frequently occur that pleasures have to be repudiated and annoyances accepted. The wise man therefore always holds in these matters to this principle of selection: he rejects pleasures to secure other greater pleasures, or else he endures pains to avoid worse pains.";
		sample = new TextSample(str, true);
		this._texts.set("english", sample);
		
		str = '!{"animIn":{"anims":[{"id":"fadeIn"}]}, "animOut":{"charDelay":0.0, "transition":"easeInBack", "anims":[{"id":"scaleOut", "charDuration":0.5}]}}!';
		str += 'Here is an image !{"defaultAnim":true}!';
		//str += '!{"pauseIn":0.1, "animIn":{"charDuration":0.25, "anims":[{"id":"fadeIn"},{"id":"scaleIn", "scaleStart":2.0, "transition":"easeOutBack"}]}, "img":{"frame":"xbox_button_color_y"}}!';
		str += '!{"animIn":{"charDuration":0.25, "anims":[{"id":"fadeIn"},{"id":"scaleIn", "scaleStart":2.0, "transition":"easeOutBack"}]}, "img":{"frame":"xbox_button_color_y"}}!';
		//str += '!{"defaultAnimIn":true}!. Here is a clip !{"pauseIn":0.1, "animIn":{"charDuration":0.25, "anims":[{"id":"fadeIn"},{"id":"scaleIn", "scaleStart":2.0, "transition":"easeOutBack"}]}, "clip":{"animation":"dpad"}}!';
		str += '!{"defaultAnimIn":true}!. Here is a clip !{"animIn":{"charDuration":0.25, "anims":[{"id":"fadeIn"},{"id":"scaleIn", "scaleStart":2.0, "transition":"easeOutBack"}]}, "clip":{"animation":"dpad"}}!';
		str += '!{"defaultAnimIn":true}!. Here is some ';
		str += '!{"anim":{"anims":[{"id":"yMove", "transition":"easeInOut", "repeatDelay":1}, {"id":"colorCycle", "colors":[{"color":"0xff0000"}, {"color":"0xff8800"}, {"color":"0xfff500"}, {"color":"0x54ff00"}, {"color":"0x00c9ff"}, {"color":"0x0014ff"}, {"color":"0x7900ff"}]}]}}!animated text';
		str += '!{"defaultAnim":true}!, !{"format":{"color":"0xff0000"}}!and here is some text in ';
		str += '!{"animIn":{"charDelay":0.25, "charDuration":0.25, "anims":[{"id":"fadeIn", "charDuration":0.1}, {"id":"yMoveIn", "transition":"easeOutBack"}]}, "format":{"style":"bold"}}!red';
		//str += '!{"animIn":{"charDelay":0.25, "charDuration":0.25, "anims":[{"id":"fade", "charDuration":0.1}]}, "format":{"style":"bold"}}!red';
		//str += '!{"defaultAnimIn":true, "pauseIn":0.1, "format":{"style":"regular"}}! which will ';
		str += '!{"defaultAnimIn":true, "format":{"style":"regular"}}! which will ';
		//str += '!{"pauseIn":0.2, "animIn":{"charDelay":0.01, "charDuration":0.2, "anims":[{"id":"scaleIn", "transition":"easeOutBack"}]}, "format":{"style":"italic"}}!suddenly';
		str += '!{"animIn":{"charDelay":0.01, "charDuration":0.2, "anims":[{"id":"scaleIn", "transition":"easeOutBack"}]}, "format":{"style":"italic"}}!suddenly';
		//str += '!{"defaultAnimIn":true, "pauseIn":0.2, "format":{"style":"regular"}}! switch back to ';
		str += '!{"defaultAnimIn":true, "format":{"style":"regular"}}! switch back to ';
		str += '!{"format":{"color":"0xffffff"}}!white again (press ';
		//str += '!{"pauseIn":0.1, "animIn":{"charDuration":0.25, "anims":[{"id":"fadeIn", "charDuration":0.1},{"id":"scaleIn", "scaleStart":2.0, "transition":"easeOutBack"}]}, "img":{"frame":"xbox_button_color_a"}}!';
		str += '!{"animIn":{"charDuration":0.25, "anims":[{"id":"fadeIn", "charDuration":0.1},{"id":"scaleIn", "scaleStart":2.0, "transition":"easeOutBack"}]}, "img":{"frame":"xbox_button_color_a"}}!';
		str += '!{"defaultAnimIn":true}!) and then go';
		str += '!{"animIn":{"charDelay":0.25, "charDuration":0.25, "anims":[{"id":"fadeIn", "transition":"easeOut"},{"id":"scaleIn", "scaleStart":3.0, "transition":"easeOutBack"}]}, "format":{"color":"0xffff00", "style":"bold"}}! yellow ';
		str += '!{"defaultAnimIn":true, "format":{"style":"regular"}}!because why not... ';
		str += '!{"animIn":{"charDelay":0.1, "anims":[{"id":"fadeIn", "charDuration":0.1}, {"id":"xMoveIn", "x":20.0, "charDuration":0.2, "transition":"easeOutBack"}]}, "format":{"color":"0x00ffff", "style":"italic"}}!Or ';
		str += '!{"anim":{"anims":[{"id":"shakeGroup", "repeatDelay":0.5, "reverseDelay":0.5}]}}!electric';
		str += '!{"anim":{"anims":[{"id":"shake", "repeatDelay":0.5, "reverseDelay":0.5}]}}! blue maybe';
		str += '!{"defaultAnim":true}! ? ';
		str += '!{"defaultAnimIn":true, "format":{"style":"regular"}}!Let\'s put another image at the end ';
		str += '!{"animIn":{"charDuration":0.25, "anims":[{"id":"fadeIn"},{"id":"scaleIn", "scaleStart":2.0, "transition":"easeOutBack"}]}, "img":{"frame":"controller_xbox360", "scale":1.0}}!.';
		str += '\n\n';
		str += '!{"defaultAnimIn":true}!And here\'s some text on ';
		str += '!{"anim":{"anims":[{"id":"rotation", "reverse":false, "delay":0.5, "repeatDelay":0.5, "degRotation":-90.0, "transition":"easeIn"}, {"id":"skewY", "reverse":false, "repeatDelay":0.5, "transition":"easeIn"}]}}!another line';
		//str += '!{"anim":{"anims":[{"id":"rotation", "reverse":true, "delay":0.5, "repeatDelay":0.5, "rotation":-1.570796, "transition":"easeIn"}]}}!another line';
		str += '!{"defaultAnim":true}! to check that the ';
		str += '!{"format":{"style":"bold", "color":"0xff00bb"}, "anim":{"anims":[{"id":"scale", "reverse":true, "charDelay":0.1}]}}!style ';
		str += '!{"format":{"style":"regular", "color":"0xffffff"}, "defaultAnim":true}!is correct, even when ';
		str += '!{"format":{"style":"bold"}, "anim":{"transition":"easeOut", "transitionReverse":"easeIn", "anims":[{"id":"scaleX", "reverse":true, "charDelay":0.1}, {"id":"scaleY", "delay":0.5, "reverse":true, "charDelay":0.1}]}}!wordwrap';
		str += '!{"format":{"style":"regular"}, "defaultAnim":true}! is turned off and previous line is cut. ';
		str += '!{"format":{"style":"outline"}, "anim":{"anims":[{"id":"rotation", "degRotation":20.0, "degRotationReverse":-20.0, "transition":"easeInBack"}, {"id":"colorOffset", "color":"0xff00ff", "reverse":true, "reverseDelay":1.0}]}}!Also let\'s use ';
		str += '!{"format":{"red":-1.0, "green":-1.0, "blue":-1.0}, "anim":{"anims":[{"id":"color", "red":-0.2, "green":-0.2, "blue":0.2, "reverseDelay":1.0, "reverse":true}, {"id":"colorOffsetCycle", "colors":[{"color":"0xff0000"}, {"color":"0xff8800"}, {"color":"0xfff500"}, {"color":"0x54ff00"}, {"color":"0x00c9ff"}, {"color":"0x0014ff"}, {"color":"0x7900ff"}]}]}}!outline style since it\'s here!';
		sample = new TextSample(str, true);
		this._texts.set("img_and_clip", sample);
		
		str = '!{"format":{"font":"arial 16", "size":0}}!Arial 16 text !{"format":{"font":"arial 24", "size":0}}!Arial 24 text !{"format":{"font":"arial 20", "size":0}}!Arial 20 text !{"format":{"font":"arial 16", "size":32}}!Arial 16x2 text !{"format":{"font":"arial 24", "size":0}}!Arial 24 text !{"format":{"font":"arial 20", "size":40}}!Arial 20x2 text';
		sample = new TextSample(str, true);
		this._texts.set("multi_size", sample);
		
		//str = "over-confident master-builder ";
		//for (i in 0...20)
		//{
			//str += "over-confident master-builder ";
		//}
		//str = "''''''''";
		//str = '\'';
		
		str = '!{"format":{"font":"arial 24", "size":96, "style":"outline"}}!O!{"format":{"font":"arial 20", "size":0, "style":"regular"}}!nce upon a time, blabla bla blablabla...';
		str += '\n!{"format":{"font":"arial 24", "size":96, "style":"outline"}}!T!{"format":{"font":"arial 20", "size":0, "style":"regular"}}!hey lived happy and had many children, blabla bla blablabla...';
		sample = new TextSample(str, true);
		this._texts.set("test", sample);
		
		str = '{"animIn":{"charDelay":0.1, "anims":[{"id":"fade", "charDuration":0.2}]}}';
		
		str = '{"animInParams":{"charDelay":0.1, "anims":[{"id":"fade", "charDuration":0.2}]}}';
		
		str = '{"animInPause":0.5}';
		
		var textWidth:Float = this.editView.displayRect.width;
		var textHeight:Float = this.editView.displayRect.height;
		this._tf = new TextField(null, this._format, this._options, textWidth, textHeight);
		this._tf.animator = Massive.animator;
		this._tf.autoPauseAnimationIn = true;
		this._tf.display = this._display;
		this._tf.textDataSafeMode = true;
		this._tf.x = this.editView.displayRect.x;
		this._tf.y = this.editView.displayRect.y;
		this._display.addLayer(this._tf);
		
		var animInSet:GroupAnimationInOutSet = GroupAnimationInOutSet.fromPool();
		var animIn:FadeIn = FadeIn.fromPool("fadeIn");
		animInSet.add(animIn);
		this._tf.animationInDefault = animInSet;
		
		this._tfCollection = ValEditor.edit(this._tf, null, this.editView.getEditContainer("TextField"));
		
		// MassiveDisplay collection
		// we're only interested in a few properties so we create a custom collection
		var float:ExposedFloatDrag;
		var select:ExposedSelect;
		
		this._displayCollection = new ExposedCollection();
		
		select = new ExposedSelect("blendMode");
		select.add(BlendMode.ADD);
		select.add(BlendMode.AUTO);
		select.add(BlendMode.BELOW);
		select.add(BlendMode.ERASE);
		select.add(BlendMode.MASK);
		select.add(BlendMode.MULTIPLY);
		select.add(BlendMode.NONE);
		select.add(BlendMode.NORMAL);
		select.add(BlendMode.SCREEN);
		this._displayCollection.addValue(select);
		
		select = new ExposedSelect("renderMode");
		select.choiceListFunction = RenderMode.getValues;
		select.valueListFunction = RenderMode.getValues;
		this._displayCollection.addValue(select);
		
		select = new ExposedSelect("colorMode");
		select.choiceListFunction = ColorMode.getValues;
		select.valueListFunction = ColorMode.getValues;
		this._displayCollection.addValue(select);
		
		float = new ExposedFloatDrag("red", null, null, null, 0.01);
		this._displayCollection.addValue(float);
		
		float = new ExposedFloatDrag("green", null, null, null, 0.01);
		this._displayCollection.addValue(float);
		
		float = new ExposedFloatDrag("blue", null, null, null, 0.01);
		this._displayCollection.addValue(float);
		
		float = new ExposedFloatDrag("alpha", null, null, null, 0.01);
		this._displayCollection.addValue(float);
		
		select = new ExposedSelect("colorOffsetMode");
		select.choiceListFunction = ColorOffsetMode.getValues;
		select.valueListFunction = ColorOffsetMode.getValues;
		this._displayCollection.addValue(select);
		
		float = new ExposedFloatDrag("redOffset", null, -10.0, 10.0, 0.01);
		this._displayCollection.addValue(float);
		
		float = new ExposedFloatDrag("greenOffset", null, -10.0, 10.0, 0.01);
		this._displayCollection.addValue(float);
		
		float = new ExposedFloatDrag("blueOffset", null, -10.0, 10.0, 0.01);
		this._displayCollection.addValue(float);
		
		float = new ExposedFloatDrag("alphaOffset", null, -10.0, 10.0, 0.01);
		this._displayCollection.addValue(float);
		
		ValEditor.edit(this._display, this._displayCollection, this.editView.getEditContainer("MassiveDisplay"));
		//\MassiveDisplay collection
		
		showText("img_and_clip");
		//showText("english");
	}
	
	private function showText(id:String):Void
	{
		var sample:TextSample = this._texts.get(id);
		if (sample.isData)
		{
			this._tf.textData = sample.text;
		}
		else
		{
			this._tf.text = sample.text;
		}
		this._tfCollection.read();
	}
	
	@:access(starling.core.Starling)
	override function onDisplayResize(evt:openfl.events.Event):Void 
	{
		super.onDisplayResize(evt);
		
		if (Starling.current.showStats)
		{
			#if flash
			if (!Starling.current.hasEventListener(Event.RENDER, updateStarlingStats))
			{
				Starling.current.addEventListener(Event.RENDER, updateStarlingStats);
			}
			#else
			Starling.current.__statsDisplay.x = this.editView.displayRect.x;
			Starling.current.__statsDisplay.y = this.editView.displayRect.y;
			#end
		}
		
		if (this._autoFill) fillDisplayArea();
		if (this._autoCenter) centerTextField();
		
		if (this._tfCollection != null) this._tfCollection.read();
	}
	
	private function centerTextField():Void
	{
		if (this._tf != null)
		{
			this._tf.x = Math.fround(this.editView.displayRect.x + (this.editView.displayRect.width - this._tf.width) / 2.0);
			this._tf.y = Math.fround(this.editView.displayRect.y + (this.editView.displayRect.height - this._tf.height) / 2.0);
		}
	}
	
	private function fillDisplayArea():Void
	{
		if (this._tf != null)
		{
			this._tf.x = this.editView.displayRect.x;
			this._tf.y = this.editView.displayRect.y;
			this._tf.width = this.editView.displayRect.width;
			this._tf.height = this.editView.displayRect.height;
		}
	}
	
	#if flash
	@:access(starling.core.Starling)
	private function updateStarlingStats(evt:Event):Void
	{
		Starling.current.removeEventListener(Event.RENDER, updateStarlingStats);
		
		Starling.current.__statsDisplay.x = this.editView.displayRect.x;
		Starling.current.__statsDisplay.y = this.editView.displayRect.y;
	}
	#end
	
	private function onEditMenuCallback(item:MenuItem):Void
	{
		switch (item.id)
		{
			case "undo" :
				ValEditor.actionStack.undo();
			
			case "redo" :
				ValEditor.actionStack.redo();
		}
	}
	
	private function onEditMenuOpen(evt:openfl.events.Event):Void
	{
		this._undoItem.enabled = ValEditor.actionStack.canUndo;
		this._redoItem.enabled = ValEditor.actionStack.canRedo;
		this._editMenuCollection.updateAll();
	}
	
	private function onOptionsMenuCallback(item:MenuItem):Void
	{
		switch (item.id)
		{
			case "ui_skin" :
				ValEditor.theme.darkMode = !ValEditor.theme.darkMode;
			
			case "auto_fill" :
				this._autoFill = !this._autoFill;
				if (this._autoFill) fillDisplayArea();
			
			case "auto_center" :
				this._autoCenter = !this._autoCenter;
				if (this._autoCenter) centerTextField();
			
			case "center" :
				centerTextField();
		}
	}
	
	private function onOptionsMenuOpen(evt:openfl.events.Event):Void
	{
		if (ValEditor.theme.darkMode)
		{
			this._uiSkinItem.text = "UI light mode";
		}
		else
		{
			this._uiSkinItem.text = "UI dark mode";
		}
		
		if (this._autoCenter)
		{
			this._autoCenterItem.text = "Auto center enabled";
		}
		else
		{
			this._autoCenterItem.text = "Auto center disabled";
		}
		
		if (this._autoFill)
		{
			this._autoFillItem.text = "Auto fill enabled";
		}
		else
		{
			this._autoFillItem.text = "Auto fill disabled";
		}
	}
	
	private function onTextMenuCallback(item:MenuItem):Void
	{
		showText(item.id);
	}
	
	private function initInputActions():Void
	{
		var keyAction:KeyAction;
		
		// undo
		keyAction = new KeyAction(InputActionID.UNDO, false, true);
		ValEditor.keyboardController.addKeyAction(Keyboard.Z, keyAction);
		
		// redo
		keyAction = new KeyAction(InputActionID.REDO, false, true);
		ValEditor.keyboardController.addKeyAction(Keyboard.Y, keyAction);
		
		ValEditor.input.addEventListener(InputActionEvent.ACTION_BEGIN, onInputActionBegin);
	}
	
	private function onInputActionBegin(evt:InputActionEvent):Void
	{
		var inputAction:InputAction = evt.action;
		
		switch (inputAction.actionID)
		{
			case InputActionID.REDO :
				ValEditor.actionStack.redo();
			
			case InputActionID.UNDO :
				ValEditor.actionStack.undo();
		}
	}
}