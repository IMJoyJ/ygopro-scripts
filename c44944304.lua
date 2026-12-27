--EMラフメイカー
-- 效果：
-- ←5 【灵摆】 5→
-- ①：1回合1次，对方场上有持有比原本攻击力高的攻击力的怪兽存在的场合才能发动。自己回复1000基本分。
-- 【怪兽效果】
-- 「娱乐伙伴 逗乐家」的①②的怪兽效果1回合只能有1次使用其中任意1个。
-- ①：这张卡的攻击宣言时才能发动。这张卡的攻击力直到战斗阶段结束时上升这张卡以及对方场上的怪兽之内持有比原本攻击力高的攻击力的怪兽数量×1000。
-- ②：持有比原本攻击力高的攻击力的这张卡被战斗·效果破坏的场合，以自己墓地1只怪兽为对象才能发动。那只怪兽特殊召唤。
function c44944304.initial_effect(c)
	-- 为灵摆怪兽添加灵摆属性及刻度相关基础效果（←5 【灵摆】 5→）
	aux.EnablePendulumAttribute(c)
	-- ①：1回合1次，对方场上有持有比原本攻击力高的攻击力的怪兽存在的场合才能发动。自己回复1000基本分。（灵摆效果）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(44944304,0))
	e1:SetCategory(CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCountLimit(1)
	e1:SetCondition(c44944304.rccon)
	e1:SetTarget(c44944304.rctg)
	e1:SetOperation(c44944304.rcop)
	c:RegisterEffect(e1)
	-- ①：这张卡的攻击宣言时才能发动。这张卡的攻击力直到战斗阶段结束时上升这张卡以及对方场上的怪兽之内持有比原本攻击力高的攻击力的怪兽数量×1000。（「娱乐伙伴 逗乐家」的①②的怪兽效果1回合只能有1次使用其中任意1个；注：atkop的e1存在YGO401缺陷）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(44944304,1))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetCountLimit(1,44944304)
	e2:SetCondition(c44944304.atkcon)
	e2:SetOperation(c44944304.atkop)
	c:RegisterEffect(e2)
	-- ②：持有比原本攻击力高的攻击力的这张卡被战斗·效果破坏的场合，以自己墓地1只怪兽为对象才能发动。那只怪兽特殊召唤。（「娱乐伙伴 逗乐家」的①②的怪兽效果1回合只能有1次使用其中任意1个。）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(44944304,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCountLimit(1,44944304)
	e3:SetCondition(c44944304.spcon)
	e3:SetTarget(c44944304.sptg)
	e3:SetOperation(c44944304.spop)
	c:RegisterEffect(e3)
end
-- 定义过滤函数：筛选表侧表示且当前攻击力高于原本攻击力的怪兽
function c44944304.rcfilter(c)
	return c:IsFaceup() and c:GetAttack()>c:GetBaseAttack()
end
-- 定义灵摆①效果的发动条件：检查对方怪兽区是否存在攻击力高于原本攻击力的表侧表示怪兽
function c44944304.rccon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查对方怪兽区域是否存在满足rcfilter条件的怪兽
	return Duel.IsExistingMatchingCard(c44944304.rcfilter,tp,0,LOCATION_MZONE,1,nil)
end
-- 定义灵摆①效果的target函数：设置对象玩家tp、参数1000及回复操作信息
function c44944304.rctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为发动者tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为回复量1000
	Duel.SetTargetParam(1000)
	-- 设置操作信息：告知引擎tp预计将回复1000基本分
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,1000)
end
-- 定义灵摆①效果的op函数：读取对象玩家和回复值并执行回复基本分
function c44944304.rcop(e,tp,eg,ep,ev,re,r,rp)
	-- 读取连锁的对象玩家p与对象参数d（1000）
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 使玩家p以效果原因回复d点基本分
	Duel.Recover(p,d,REASON_EFFECT)
end
-- 定义怪兽①效果的发动条件：自身或对方怪兽区存在至少1只攻击力高于原本攻击力的怪兽
function c44944304.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自身是否满足攻击力高于原本攻击力，或对方怪兽区是否存在满足条件的怪兽
	return c44944304.rcfilter(e:GetHandler()) or Duel.IsExistingMatchingCard(c44944304.rcfilter,tp,0,LOCATION_MZONE,1,nil)
end
-- 定义怪兽①效果的op函数：重新统计自身及对方场上符合条件怪兽数并令自身攻击力上升ct×1000（注：e1存在YGO401缺陷）
function c44944304.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToBattle() or c:IsFacedown() then return end
	-- 统计对方怪兽区攻击力高于原本攻击力的表侧表示怪兽数量
	local ct=Duel.GetMatchingGroupCount(c44944304.rcfilter,tp,0,LOCATION_MZONE,nil)
	if c44944304.rcfilter(c) then ct=ct+1 end
	if ct>0 then
		-- 这张卡的攻击力直到战斗阶段结束时上升这张卡以及对方场上的怪兽之内持有比原本攻击力高的攻击力的怪兽数量×1000。（注：真实缺陷/YGO401，e1缺少+RESET_DISABLE）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(1000*ct)
		-- 【真实缺陷 / YGO401】仅作用于自身的怪兽攻守变化效果（atkop的e1：EFFECT_TYPE_SINGLE＋EFFECT_UPDATE_ATTACK，owner==handler）未在SetReset中包含+RESET_DISABLE。虽未设EFFECT_FLAG_CANNOT_DISABLE且持续到PHASE_BATTLE结束（无限泡影等持续到回合末的效果通常会在同回合先覆盖完毕），但在战斗阶段内无效被提前解除（如技能抽取被破坏离场）的场景下，据ocgcore(card.cpp:1750,2145)，e1未被重置移除会导致攻击力上升效果错误回弹恢复，违反官方OCG FAQ 18191原则。建议改为e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_BATTLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
		c:RegisterEffect(e1)
	end
end
-- 定义怪兽②效果的发动条件：自身先前在怪兽区且当时攻击力高于原本攻击力，并被战斗或效果破坏
function c44944304.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT+REASON_BATTLE) and c:IsPreviousLocation(LOCATION_MZONE) and c:GetPreviousAttackOnField()>c:GetBaseAttack()
end
-- 定义特殊召唤目标过滤函数：检查墓地怪兽能否以本效果特殊召唤至自己场上
function c44944304.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义怪兽②效果的target函数：检查chkc有效性（自己墓地且可特殊召唤的怪兽）
function c44944304.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp)
		and chkc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 发动条件检查：确认自己怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检查：确认自己墓地存在至少1只可被取为对象并特殊召唤的怪兽
		and Duel.IsExistingTarget(c44944304.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 发送提示信息，引导玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只可特殊召唤的怪兽作为连锁对象
	local g=Duel.SelectTarget(tp,c44944304.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息：告知引擎预计特殊召唤目标怪兽g
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 定义怪兽②效果的处理函数：若目标仍与效果保持关联则将其表侧表示特殊召唤
function c44944304.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁目标怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽tc以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
