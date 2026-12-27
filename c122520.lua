--EMスカイ・ピューピル
-- 效果：
-- 「娱乐伙伴 天空徒弟」的①的效果1回合只能使用1次。
-- ①：让自己场上1只5星以上的「娱乐伙伴」怪兽回到持有者手卡才能发动。这张卡从手卡特殊召唤。这个效果在对方回合也能发动。
-- ②：这张卡和对方怪兽进行战斗的场合，直到伤害步骤结束时那只怪兽的效果无效化。
-- ③：自己场上有其他的「娱乐伙伴」怪兽存在的场合，这张卡向对方怪兽攻击的伤害计算前才能发动。那只对方怪兽破坏。
function c122520.initial_effect(c)
	-- ①：让自己场上1只5星以上的「娱乐伙伴」怪兽回到持有者手卡才能发动。这张卡从手卡特殊召唤。这个效果在对方回合也能发动。（注：sptg使用GetLocationCount>-1存在EMZ满场空发缺陷，见第47行诊断）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(122520,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCountLimit(1,122520)
	e1:SetCost(c122520.spcost)
	e1:SetTarget(c122520.sptg)
	e1:SetOperation(c122520.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡和对方怪兽进行战斗的场合，直到伤害步骤结束时那只怪兽的效果无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_DISABLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetTarget(c122520.distg)
	c:RegisterEffect(e2)
	-- ③：自己场上有其他的「娱乐伙伴」怪兽存在的场合，这张卡向对方怪兽攻击的伤害计算前才能发动。那只对方怪兽破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(122520,1))
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_CONFIRM)
	e3:SetCondition(c122520.descon)
	e3:SetTarget(c122520.destg)
	e3:SetOperation(c122520.desop)
	c:RegisterEffect(e3)
end
-- Cost过滤函数：筛选自己场上表侧表示、5星以上且可作为Cost返回手卡的「娱乐伙伴」怪兽。
function c122520.spcfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9f) and c:IsLevelAbove(5) and c:IsAbleToHandAsCost()
end
-- ①效果的Cost函数：检查并选择自己怪兽区1只5星以上的「娱乐伙伴」怪兽返回手卡。
function c122520.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在至少1只满足spcfilter的5星以上「娱乐伙伴」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c122520.spcfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己玩家发送提示：请选择要返回手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让自己在自己怪兽区选择1只满足spcfilter的怪兽作为Cost。
	local g=Duel.SelectMatchingCard(tp,c122520.spcfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 将所选怪兽以REASON_COST返回持有者手卡。
	Duel.SendtoHand(g,nil,REASON_COST)
end
-- ①效果的发动检测与信息设置：检查怪兽区位置与自身能否被特殊召唤（注：第47行GetLocationCount>-1会误计EMZ腾出空位，应配合Cost改用Duel.GetMZoneCount）。
function c122520.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 【脚本缺陷/YGO355】Cost从LOCATION_MZONE（含额外怪兽区EMZ）选择怪兽返回手卡（如从额外卡组灵摆召唤到EMZ的5星以上「娱乐伙伴」灵摆怪兽可通过IsAbleToHandAsCost）；当主要怪兽区已满（GetLocationCount==0）时，0>-1仍返回true，把EMZ怪兽弹回手卡后主要怪兽区依然没有空位，导致满场空发无法特殊召唤。应改用Duel.GetMZoneCount在Cost/Target中联合校验腾出格数。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：这张卡本身以CATEGORY_SPECIAL_SUMMON特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：若这张卡仍与效果关联，则将其从手卡特殊召唤。
function c122520.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到自己场上。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
-- ②效果的作用目标判定：仅对正在与这张卡进行战斗的对方怪兽适用效果无效。
function c122520.distg(e,c)
	return c==e:GetHandler():GetBattleTarget()
end
-- 过滤函数：筛选表侧表示的「娱乐伙伴」怪兽。
function c122520.descfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9f)
end
-- ③效果的发动条件：检查自己怪兽区是否存在除这张卡以外的其他表侧「娱乐伙伴」怪兽。
function c122520.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己怪兽区除自身外是否还有至少1只表侧「娱乐伙伴」怪兽。
	return Duel.IsExistingMatchingCard(c122520.descfilter,tp,LOCATION_MZONE,0,1,e:GetHandler())
end
-- ③效果的发动检测与信息设置：确认攻击者是这张卡且存在攻击对象，将其设为广义对象并设置破坏操作信息。
function c122520.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取当前被攻击的目标怪兽。
	local t=Duel.GetAttackTarget()
	-- 检查此次攻击的怪兽是否为这张卡且存在有效的攻击对象。
	if chk==0 then return Duel.GetAttacker()==e:GetHandler() and t~=nil end
	-- 将攻击对象怪兽设置为当前连锁的关联对象。
	Duel.SetTargetCard(t)
	-- 设置操作信息：将攻击对象怪兽以CATEGORY_DESTROY破坏。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,t,1,0,0)
end
-- ③效果的处理函数：获取关联的攻击对象，若其仍与本次战斗关联则将其破坏。
function c122520.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的攻击对象怪兽。
	local t=Duel.GetFirstTarget()
	if t:IsRelateToBattle() then
		-- 以效果原因破坏该攻击对象怪兽。
		Duel.Destroy(t,REASON_EFFECT)
	end
end
