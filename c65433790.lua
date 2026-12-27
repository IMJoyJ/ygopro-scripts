--Battle Royal Mode－Joining
-- 效果：
-- 以场上1只效果怪兽为对象才能把这张卡发动。
-- ①：只要这张卡在魔法与陷阱区域存在，作为对象的怪兽1回合最多2次不会被战斗破坏。作为对象的怪兽被战斗破坏时让造成破坏的玩家回复2000基本分。
-- ②：从回合玩家来看的对方玩家因战斗·效果受到伤害的场合发动。那个对方玩家可以让以下效果适用。
-- ●从手卡·卡组把1只4星以下的怪兽特殊召唤，失去2000基本分。
function c65433790.initial_effect(c)
	-- 以场上1只效果怪兽为对象才能把这张卡发动。（持续取对象并将该怪兽设为卡片对象）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c65433790.target)
	e1:SetOperation(c65433790.tgop)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，作为对象的怪兽1回合最多2次不会被战斗破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_TARGET)
	e2:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(2)
	e2:SetValue(c65433790.indct)
	c:RegisterEffect(e2)
	-- 作为对象的怪兽被战斗破坏时让造成破坏的玩家回复2000基本分。（用离场连续效果监听对象怪兽因战斗破坏离场）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c65433790.rccon)
	e3:SetOperation(c65433790.rcop)
	c:RegisterEffect(e3)
	-- ②：从回合玩家来看的对方玩家因战斗·效果受到伤害的场合发动。那个对方玩家可以让以下效果适用。●从手卡·卡组把1只4星以下的怪兽特殊召唤，失去2000基本分。（【脚本缺陷/YGO266】e4未声明CATEGORY_DECKDES且未设置SetTarget/SetOperationInfo标注LOCATION_DECK，会导致非伤害步骤触发时《灰流丽》无法连锁）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(65433790,0))  --"受到伤害的场合发动"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_DAMAGE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e4:SetCondition(c65433790.spcon)
	e4:SetOperation(c65433790.spop)
	c:RegisterEffect(e4)
end
-- 对象怪兽过滤函数：筛选表侧表示的效果怪兽。
function c65433790.filter(c)
	return c:IsType(TYPE_EFFECT) and c:IsFaceup()
end
-- 发动检查与取对象函数：确认并选择场上1只表侧表示的效果怪兽作为对象。
function c65433790.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c65433790.filter(chkc) end
	-- 发动条件检查：确认双方怪兽区域是否存在至少1只表侧表示且可成为对象的效果怪兽。
	if chk==0 then return Duel.IsExistingTarget(c65433790.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向玩家发送“请选择效果的对象”的选卡提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从双方怪兽区域选择1只表侧表示的效果怪兽作为当前连锁的对象。
	local g=Duel.SelectTarget(tp,c65433790.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 发动处理函数：若自身与对象怪兽仍关联效果且对象表侧表示，则建立持续卡片对象关系。
function c65433790.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		c:SetCardTarget(tc)
	end
end
-- 战破抗性值函数：仅当破坏原因为战斗破坏（REASON_BATTLE）时生效。
function c65433790.indct(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 回复效果条件函数：检查当前持续对象怪兽存在、位于离场卡片组eg中且因战斗破坏离场。
function c65433790.rccon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	return tc and eg:IsContains(tc) and tc:IsReason(REASON_BATTLE)
end
-- 回复效果处理函数：获取持续对象怪兽并让造成破坏的玩家回复2000基本分。
function c65433790.rcop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	-- 以效果原因让造成该怪兽破坏的玩家回复2000基本分。
	Duel.Recover(tc:GetReasonPlayer(),2000,REASON_EFFECT)
end
-- ②效果的发动条件函数：判断受到伤害的玩家不是当前回合玩家。
function c65433790.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断受到伤害的玩家ep与当前回合玩家不同。
	return ep~=Duel.GetTurnPlayer()
end
-- ②效果的特殊召唤过滤函数：筛选等级4以下且能被当前效果特殊召唤的怪兽。
function c65433790.spfilter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的处理函数：若受到伤害的玩家ep怪兽区有空位且手卡·卡组有符合条件怪兽，则询问ep是否特殊召唤；若特召成功则使其失去2000基本分。
function c65433790.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若受到伤害的玩家ep的怪兽区域没有可用空位则直接结束处理。
	if Duel.GetLocationCount(ep,LOCATION_MZONE)<=0 then return end
	-- 获取受到伤害的玩家ep手卡与卡组中满足条件的4星以下怪兽组。
	local g=Duel.GetMatchingGroup(c65433790.spfilter,ep,LOCATION_HAND+LOCATION_DECK,0,nil,e,ep)
	-- 判断存在可特殊召唤的怪兽，并询问受到伤害的玩家ep是否特殊召唤。
	if g:GetCount()>0 and Duel.SelectYesNo(ep,aux.Stringid(65433790,1)) then  --"是否特殊召唤？"
		-- 向受到伤害的玩家ep发送“请选择要特殊召唤的卡”的选卡提示消息。
		Duel.Hint(HINT_SELECTMSG,ep,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sc=g:Select(ep,1,1,nil)
		-- 将所选怪兽表侧表示特殊召唤到ep场上，并判断特召数量是否大于0。【真实脚本缺陷/YGO266】本发动型效果处理中包含从卡组特殊召唤怪兽，但e4未声明CATEGORY_DECKDES，且未配置SetTarget/Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,LOCATION_DECK)；实际影响是在非伤害步骤（效果伤害触发时）《灰流丽》无法正常连锁；正确做法是在e4:SetCategory中加入CATEGORY_DECKDES，并补充SetTarget调用SetOperationInfo标注LOCATION_DECK。
		if Duel.SpecialSummon(sc,0,ep,ep,false,false,POS_FACEUP)>0 then
			-- 将受到伤害的玩家ep的当前基本分减少2000（直接调用SetLP实现“失去基本分”）。
			Duel.SetLP(ep,Duel.GetLP(ep)-2000)
		end
	end
end
