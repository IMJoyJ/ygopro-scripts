--グリズリーファザー
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡被战斗破坏送去墓地时才能发动。从卡组把1只攻击力1400的4星怪兽特殊召唤。自己墓地有攻击力1400的4星怪兽2只以上存在的场合，也能作为代替把1只通常怪兽特殊召唤。
-- ②：自己场上有效果怪兽以外的表侧表示怪兽存在，对方把怪兽的效果发动时，把墓地的这张卡除外才能发动。那个发动无效并破坏。
local s,id,o=GetID()
-- 初始化卡片效果：注册①战斗破坏送墓时特召效果与②墓地除外无效对方怪兽效果（本卡卡名的②效果1回合只能使用1次）
function s.initial_effect(c)
	-- ①：这张卡被战斗破坏送去墓地时才能发动。从卡组把1只攻击力1400的4星怪兽特殊召唤。自己墓地有攻击力1400的4星怪兽2只以上存在的场合，也能作为代替把1只通常怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_DESTROYED)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己场上有效果怪兽以外的表侧表示怪兽存在，对方把怪兽的效果发动时，把墓地的这张卡除外才能发动。那个发动无效并破坏。（另注：Property仅设EFFECT_FLAG_DAMAGE_STEP而未设EFFECT_FLAG_DAMAGE_CAL，若需在伤害计算时发动可能无法对应）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"发动无效"
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.ngcon)
	-- 使用通用代价函数aux.bfgcost：检查并将墓地的这张卡表侧除外作为发动代价
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.ngtg)
	e2:SetOperation(s.ngop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件函数：确认这张卡被战斗破坏后当前位于墓地
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE)
end
-- ①效果的目标过滤函数：卡组中攻击力1400的4星怪兽，或己方墓地已有2只以上攻击力1400的4星怪兽时的任意通常怪兽，且可被特殊召唤
function s.spfilter1(c,e,tp)
	return (c:IsAttack(1400) and c:IsLevel(4)
		-- 替代条件：己方墓地存在至少2只攻击力1400的4星怪兽时，允许改为选择通常怪兽
		or Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_GRAVE,0,2,nil) and c:IsType(TYPE_NORMAL))
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 墓地计数辅助过滤函数：判定怪兽是否为攻击力1400且等级4
function s.spfilter2(c,e,tp)
	return c:IsAttack(1400) and c:IsLevel(4)
end
-- ①效果的目标函数：检查怪兽区空位及卡组是否存在符合条件可特殊召唤的怪兽，并登记卡组特召操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方卡组是否存在至少1只满足s.spfilter1的怪兽
		and Duel.IsExistingMatchingCard(s.spfilter1,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置从自己卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：若仍有空位，则从卡组选择1只符合条件的怪兽表侧特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认自己怪兽区有空位，否则中断
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示自己选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组选择1只满足s.spfilter1条件的怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter1,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的场地怪兽过滤函数：判定是否为非效果怪兽的表侧表示怪兽
function s.ngfilter(c)
	return not c:IsType(TYPE_EFFECT) and c:IsFaceup()
end
-- ②效果的发动条件函数：判定对方发动了怪兽效果、该连锁发动可被无效，且己方场上有非效果怪兽的表侧表示怪兽
function s.ngcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【YGO104/误报（仅风格建议）】判定发动者为对方且是可被无效的怪兽效果。经核查ocgcore/processor.cpp:4286，EVENT_CHAINING传入的rp为clit.triggering_player，始终是0或1而不会为PLAYER_NONE，故rp~=tp在本场景与rp==1-tp完全等价、无实际缺陷；若为统一风格可改写为rp==1-tp
	return rp~=tp and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
		-- 检查自己怪兽区是否存在至少1只非效果怪兽的表侧表示怪兽
		and Duel.IsExistingMatchingCard(s.ngfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ②效果的目标函数：登记无效该连锁发动的操作信息，若发动源头卡与该效果关联且可被破坏则同时登记破坏操作信息
function s.ngtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置使该连锁发动无效的操作信息
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置破坏该连锁发动源头卡的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ②效果的处理函数：无效该连锁的发动，成功且发动源头卡仍与该连锁关联时将其破坏
function s.ngop(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试无效该连锁的发动，并确认发动源头卡仍与该连锁关联
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToChain(ev) then
		-- 以效果原因破坏发动源头卡
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
