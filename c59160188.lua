--闇黒世界－シャドウ・ディストピア－
-- 效果：
-- ①：场上的表侧表示怪兽变成暗属性。
-- ②：1回合1次，自己为让卡的效果发动而把自己场上的怪兽解放的场合，可以作为自己场上1只怪兽的代替而把对方场上1只暗属性怪兽解放。
-- ③：自己·对方的结束阶段发动。把最多有这个回合这张卡表侧表示存在的状态被解放的怪兽数量的「暗影衍生物」（恶魔族·暗·3星·攻/守1000）在回合玩家的场上尽可能守备表示特殊召唤。
function c59160188.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：场上的表侧表示怪兽变成暗属性。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	-- 效果适用对象为双方怪兽区域中的所有表侧表示怪兽
	e2:SetTarget(aux.TargetBoolFunction(Card.IsFaceup))
	e2:SetValue(ATTRIBUTE_DARK)
	c:RegisterEffect(e2)
	-- ②：1回合1次，自己为让卡的效果发动而把自己场上的怪兽解放的场合，可以作为自己场上1只怪兽的代替而把对方场上1只暗属性怪兽解放。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_EXTRA_RELEASE_NONSUM)
	e3:SetRange(LOCATION_FZONE)
	e3:SetTargetRange(0,LOCATION_MZONE)
	-- 可作为代替解放的对方怪兽范围限定为暗属性怪兽
	e3:SetTarget(aux.TargetBoolFunction(Card.IsAttribute,ATTRIBUTE_DARK))
	e3:SetCountLimit(1)
	e3:SetValue(c59160188.relval)
	c:RegisterEffect(e3)
	-- 统计③效果所需的数量：记录这个回合这张卡表侧表示存在的状态下被解放的怪兽数量
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_RELEASE)
	e4:SetRange(LOCATION_FZONE)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetOperation(c59160188.regop)
	c:RegisterEffect(e4)
	-- ③：自己·对方的结束阶段发动。把最多有这个回合这张卡表侧表示存在的状态被解放的怪兽数量的「暗影衍生物」（恶魔族·暗·3星·攻/守1000）在回合玩家的场上尽可能守备表示特殊召唤。
	local e5=Effect.CreateEffect(c)
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e5:SetCode(EVENT_PHASE+PHASE_END)
	e5:SetRange(LOCATION_FZONE)
	e5:SetCountLimit(1)
	e5:SetTarget(c59160188.sptg)
	e5:SetOperation(c59160188.spop)
	c:RegisterEffect(e5)
end
-- ②效果代替解放的适用判定：仅在效果发动代价(REASON_COST)解放，且相关效果为发动型效果或处于跨卡协作标记c59160188.re_activated开启期间时适用
function c59160188.relval(e,re,r,rp)
	-- 判定是否属于“为让卡的效果发动而解放”的代价解放；此处LUA103为误报，c59160188.re_activated是合法的跨卡协作标记，融合咒印生物系列(15717011/52101615/88696724)在目标阶段解放融合素材时会将其临时置为true以配合本效果判定
	return (c59160188.re_activated or re:IsActivated()) and bit.band(r,REASON_COST)~=0
end
-- 过滤被解放的卡片是否为怪兽：若原先在场上则读取其离场前的卡片类型，否则读取当前卡片类型
function c59160188.regfilter(c)
	local typ=c:IsPreviousLocation(LOCATION_ONFIELD) and c:GetPreviousTypeOnField() or c:GetType()
	return typ&TYPE_MONSTER>0
end
-- 统计本次事件中被解放的怪兽数量，并通过FlagEffectLabel在本卡表侧存在且直到回合结束前持续累加
function c59160188.regop(e,tp,eg,ep,ev,re,r,rp)
	local mct=eg:FilterCount(c59160188.regfilter,nil)
	if mct==0 then return end
	local c=e:GetHandler()
	local ct=c:GetFlagEffectLabel(59160188)
	if ct then
		c:SetFlagEffectLabel(59160188,ct+mct)
	else
		c:RegisterFlagEffect(59160188,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,mct)
	end
end
-- ③效果必发发动信息登记：始终返回true，若本回合已记录被解放怪兽数量则登记对应的衍生物与特殊召唤操作信息
function c59160188.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local ct=e:GetHandler():GetFlagEffectLabel(59160188)
	if ct then
		-- 设置操作信息：本次效果预计生成ct只衍生物
		Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,ct,0,0)
		-- 设置操作信息：本次效果预计特殊召唤ct只怪兽
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,ct,0,0)
	end
end
-- ③效果处理：读取本回合被解放怪兽数，结合回合玩家可用怪兽区格数与【青眼精灵龙】限制，尽可能在其场上守备表示特殊召唤「暗影衍生物」
function c59160188.spop(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetHandler():GetFlagEffectLabel(59160188)
	if not ct then return end
	-- 获取当前的回合玩家编号
	local p=Duel.GetTurnPlayer()
	-- 检查是否可以向回合玩家场上守备表示特殊召唤「暗影衍生物」（恶魔族·暗·3星·攻/守1000）
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,59160189,0,TYPES_TOKEN_MONSTER,1000,1000,3,RACE_FIEND,ATTRIBUTE_DARK,POS_FACEUP_DEFENSE,p) then return end
	-- 获取回合玩家怪兽区域当前的可用空位数量
	local ft=Duel.GetLocationCount(p,LOCATION_MZONE)
	ct=math.min(ct,ft)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if ct>1 and Duel.IsPlayerAffectedByEffect(p,59822133) then ct=1 end
	for i=1,ct do
		-- 创建1只「暗影衍生物」(59160189)
		local token=Duel.CreateToken(tp,59160189)
		-- 分步将该「暗影衍生物」表侧守备表示特殊召唤到回合玩家场上
		Duel.SpecialSummonStep(token,0,tp,p,false,false,POS_FACEUP_DEFENSE)
	end
	-- 完成所有分步特殊召唤的统一结算并触发召唤相关时点
	Duel.SpecialSummonComplete()
end
