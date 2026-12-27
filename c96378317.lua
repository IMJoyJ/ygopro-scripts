--鉄獣の邂逅
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己场上的连接状态的兽族·兽战士族·鸟兽族怪兽任意数量为对象才能发动。那些怪兽的攻击力直到回合结束时上升700。
-- ②：自己场上的连接状态的兽族·兽战士族·鸟兽族怪兽被战斗·效果破坏的场合，可以作为代替把墓地的这张卡除外。
function c96378317.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：以自己场上的连接状态的兽族·兽战士族·鸟兽族怪兽任意数量为对象才能发动。那些怪兽的攻击力直到回合结束时上升700。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(96378317,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	e1:SetCountLimit(1,96378317)
	-- 发动条件：允许在伤害步骤中伤害计算前发动（速攻魔法改变攻击力的常规限制）。
	e1:SetCondition(aux.dscon)
	e1:SetTarget(c96378317.target)
	e1:SetOperation(c96378317.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己场上的连接状态的兽族·兽战士族·鸟兽族怪兽被战斗·效果破坏的场合，可以作为代替把墓地的这张卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(96378317,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,96378318)
	e2:SetValue(c96378317.replaceval)
	e2:SetTarget(c96378317.replacetg)
	e2:SetOperation(c96378317.replaceop)
	c:RegisterEffect(e2)
end
-- 过滤条件：自己场上表侧表示的连接状态的兽族·兽战士族·鸟兽族怪兽。
function c96378317.atkfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_BEAST+RACE_BEASTWARRIOR+RACE_WINDBEAST) and c:IsLinkState()
end
-- ①效果的对象检查与选择函数：检查并选择自己场上任意数量符合条件的怪兽作为对象（第34行 chkc 校验存在方法名拼写缺陷，见该行注释）。
function c96378317.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷(LUA102)】核查 ocgcore（libcard.cpp）仅注册了单 l 的 Card:IsControler，不存在 ':IsController'，当发生对象转移校验（chkc 非空）时会触发 Lua 运行时错误报错；同行的 YGO304（缺少单侧控制者限定）系该拼写错误引发的连带误报，修正为 chkc:IsControler(tp) 即可同时消除两项诊断。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsController(tp) and c96378317.atkfilter(chkc) end
	-- 发动合法性检查：确认自己怪兽区域至少有1只符合条件且可成为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c96378317.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 选择自己怪兽区域任意数量（1～99只）符合条件的怪兽作为效果对象。
	Duel.SelectTarget(tp,c96378317.atkfilter,tp,LOCATION_MZONE,0,1,99,nil)
end
-- ①效果处理函数：筛选仍与效果保持联系且处于表侧表示的对象怪兽，逐一使其攻击力直到回合结束时上升700。
function c96378317.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的全部对象卡，并过滤出仍与效果有联系且为表侧表示的怪兽。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e):Filter(Card.IsFaceup,nil)
	local tc=g:GetFirst()
	while tc do
		-- 那些怪兽的攻击力直到回合结束时上升700。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(700)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		tc=g:GetNext()
	end
end
-- 代替破坏过滤条件：自己怪兽区域表侧表示、连接状态的兽族·兽战士族·鸟兽族怪兽，即将被战斗或效果破坏且尚未被其他代破效果替换。
function c96378317.replaceft(c,tp)
	return c:IsFaceup() and c:IsRace(RACE_BEAST+RACE_BEASTWARRIOR+RACE_WINDBEAST) and c:IsLinkState()
		and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsReason(REASON_EFFECT+REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
end
-- ②效果代破触发判定：确认墓地中的这张卡可被除外且事件组中存在符合条件的待破坏怪兽，并询问是否适用代破。
function c96378317.replacetg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(c96378317.replaceft,1,nil,tp) end
	-- 询问控制者是否发动墓地中这张卡的代替破坏效果（96为默认代破提示文字）。
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
-- 判定哪些即将破坏的怪兽受到本次代替破坏效果的保护。
function c96378317.replaceval(e,c)
	return c96378317.replaceft(c,e:GetHandlerPlayer())
end
-- ②效果代破操作：将墓地的这张卡以代替破坏为理由除外。
function c96378317.replaceop(e,tp,eg,ep,ev,re,r,rp)
	-- 把墓地的这张卡表侧表示除外，以代替破坏。
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT+REASON_REPLACE)
end
