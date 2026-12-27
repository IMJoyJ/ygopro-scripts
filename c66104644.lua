--マギステル・オブ・エンディミオン
-- 效果：
-- ←8 【灵摆】 8→
-- ①：每次自己或者对方把魔法卡发动，给这张卡放置1个魔力指示物。
-- ②：把这张卡3个魔力指示物取除才能发动。自己的额外卡组1只表侧表示的可以放置魔力指示物的怪兽和灵摆区域的这张卡特殊召唤，给那2只各放置1个魔力指示物。
-- 【怪兽效果】
-- 自己对「恩底弥翁的统领」1回合只能有1次特殊召唤。
-- ①：这张卡的攻击宣言时才能发动。给这张卡放置1个魔力指示物。
-- ②：对方回合1次，把自己场上3个魔力指示物取除才能发动。可以放置魔力指示物的1只怪兽从卡组特殊召唤。
-- ③：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。那之后，这张卡放置过的数量的魔力指示物给这张卡放置。
function c66104644.initial_effect(c)
	c:EnableCounterPermit(0x1,LOCATION_PZONE+LOCATION_MZONE)
	-- 为灵摆怪兽c注册灵摆属性（灵摆召唤及作为灵摆卡在灵摆区域发动）
	aux.EnablePendulumAttribute(c)
	c:SetSPSummonOnce(66104644)
	-- 灵摆效果①的辅助前置记录：①：每次自己或者对方把魔法卡发动，给这张卡放置1个魔力指示物（在效果发动时点记录连锁标志）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetRange(LOCATION_PZONE)
	-- 调用aux.chainreg，在连锁发动时为这张卡打上FLAG_ID_CHAINING标志，供后续连锁处理结束时确认这张卡当时已在场上
	e1:SetOperation(aux.chainreg)
	c:RegisterEffect(e1)
	-- ①：每次自己或者对方把魔法卡发动，给这张卡放置1个魔力指示物。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetRange(LOCATION_PZONE)
	e2:SetOperation(c66104644.counterop)
	c:RegisterEffect(e2)
	-- ②：把这张卡3个魔力指示物取除才能发动。自己的额外卡组1只表侧表示的可以放置魔力指示物的怪兽和灵摆区域的这张卡特殊召唤，给那2只各放置1个魔力指示物。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(66104644,0))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_PZONE)
	e3:SetCost(c66104644.spcost)
	e3:SetTarget(c66104644.sptg)
	e3:SetOperation(c66104644.spop)
	c:RegisterEffect(e3)
	-- 【怪兽效果】①：这张卡的攻击宣言时才能发动。给这张卡放置1个魔力指示物。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(66104644,1))  --"放置指示物"
	e4:SetCategory(CATEGORY_COUNTER)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_ATTACK_ANNOUNCE)
	e4:SetTarget(c66104644.countertg2)
	e4:SetOperation(c66104644.counterop2)
	c:RegisterEffect(e4)
	-- ②：对方回合1次，把自己场上3个魔力指示物取除才能发动。可以放置魔力指示物的1只怪兽从卡组特殊召唤。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(66104644,2))  --"取除指示物从卡组特殊召唤"
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetCode(EVENT_FREE_CHAIN)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1)
	e5:SetHintTiming(0,TIMING_END_PHASE)
	e5:SetCondition(c66104644.spcon2)
	e5:SetCost(c66104644.spcost2)
	e5:SetTarget(c66104644.sptg2)
	e5:SetOperation(c66104644.spop2)
	c:RegisterEffect(e5)
	-- ③：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。那之后，这张卡放置过的数量的魔力指示物给这张卡放置。
	local e6=Effect.CreateEffect(c)
	-- [脚本缺陷/YGO261] e6（怪兽③：破坏后放置到灵摆区域）错用了 aux.Stringid(66104644,1)（放置指示物），与 e4（怪兽①）重复；CDB 中已存在未引用的文本槽 idx=3（放置到灵摆区域）。实际影响：发动怪兽③效果时界面提示会错误显示为「放置指示物」。正确思路：将此处索引改为 3。
	e6:SetDescription(aux.Stringid(66104644,1))  --"放置指示物"
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetProperty(EFFECT_FLAG_DELAY)
	e6:SetCode(EVENT_DESTROYED)
	e6:SetCondition(c66104644.pencon)
	e6:SetTarget(c66104644.pentg)
	e6:SetOperation(c66104644.penop)
	c:RegisterEffect(e6)
	-- 怪兽③的辅助记录：在怪兽区域的这张卡即将离场前（EVENT_LEAVE_FIELD_P），记录当时自身放置过的魔力指示物数量供e6使用。
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e7:SetCode(EVENT_LEAVE_FIELD_P)
	e7:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e7:SetOperation(c66104644.regop)
	e7:SetLabelObject(e6)
	c:RegisterEffect(e7)
end
c66104644.mentioned_counter={
	[0x1]=true,
}
-- 当作为卡的发动的魔法卡连锁处理结束且这张卡在连锁发动时已在场上存在，给这张卡放置1个魔力指示物
function c66104644.counterop(e,tp,eg,ep,ev,re,r,rp)
	if re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL) and e:GetHandler():GetFlagEffect(FLAG_ID_CHAINING)>0 then
		e:GetHandler():AddCounter(0x1,1)
	end
end
-- 灵摆②代价：检查并取除这张卡上的3个魔力指示物
function c66104644.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanRemoveCounter(tp,0x1,3,REASON_COST) end
	e:GetHandler():RemoveCounter(tp,0x1,3,REASON_COST)
end
-- 灵摆②额外卡组筛选函数：表侧表示、可放置魔力指示物、能被放置1个魔力指示物、能被特殊召唤且有可用的额外怪兽区空位
function c66104644.spfilter(c,e,tp)
	-- 检查卡片是否为表侧表示、可以放置魔力指示物，且当前玩家能否给该卡放置1个魔力指示物
	return c:IsFaceup() and c:IsCanHaveCounter(0x1) and Duel.IsCanAddCounter(tp,0x1,1,c)
		-- 检查卡片是否可以被此效果特殊召唤，且存在可用的额外卡组特殊召唤区域
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 灵摆②发动条件与对象信息检查：确认有足够怪兽区空位、未受禁止同时特召2只以上的限制、自身和额外卡组目标均可特召且能放置魔力指示物，并设置特殊召唤操作信息
function c66104644.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>=1
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and Duel.GetUsableMZoneCount(tp)>=2 and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查灵摆区域的这张卡自身能否被此效果特殊召唤，且能否被放置1个魔力指示物
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.IsCanAddCounter(tp,0x1,1,c)
		-- 检查额外卡组是否存在至少1只满足spfilter条件的表侧表示怪兽
		and Duel.IsExistingMatchingCard(c66104644.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 设置当前连锁的特殊召唤操作信息（预计特殊召唤包含这张卡在内的2只怪兽，来源涉及额外卡组）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,2,tp,LOCATION_EXTRA)
end
-- 灵摆②效果处理：检查自己怪兽区空位及是否受到青眼精灵龙等禁止同时特召2只以上的效果影响，若满足则继续执行
function c66104644.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区空位是否少于1个（不足则无法继续特殊召唤）
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<1
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		or Duel.GetUsableMZoneCount(tp)<1 or Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 向自己发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己的额外卡组选择1只满足spfilter条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c66104644.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 分步将选中的额外卡组怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummonStep(g:GetFirst(),0,tp,tp,false,false,POS_FACEUP)
		-- 分步将灵摆区域的这张卡表侧表示特殊召唤到自己场上
		Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP)
		-- 完成上述分步特殊召唤，使2只怪兽视为同时特殊召唤
		Duel.SpecialSummonComplete()
		g:AddCard(c)
		-- 遍历刚刚特殊召唤的那2只怪兽，依次给它们各放置1个魔力指示物
		for tc in aux.Next(g) do
			tc:AddCounter(0x1,1)
		end
	end
end
-- 怪兽①发动检查与操作信息设置：确认这张卡可以放置1个魔力指示物，并设置指示物操作信息
function c66104644.countertg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanAddCounter(0x1,1) end
	-- 设置当前连锁的放置指示物操作信息（预计放置1个指示物）
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0)
end
-- 怪兽①效果处理：给这张卡放置1个魔力指示物
function c66104644.counterop2(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():AddCounter(0x1,1)
end
-- 怪兽②发动条件：仅限对方回合才能发动
function c66104644.spcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为对方（1-tp）
	return Duel.GetTurnPlayer()==1-tp
end
-- 怪兽②代价：检查并从自己场上取除3个魔力指示物
function c66104644.spcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否可以作为代价取除3个魔力指示物
	if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,0x1,3,REASON_COST) end
	-- 从自己场上取除3个魔力指示物
	Duel.RemoveCounter(tp,1,0,0x1,3,REASON_COST)
end
-- 怪兽②卡组筛选函数：可以放置魔力指示物且可以被此效果特殊召唤的怪兽
function c66104644.spfilter2(c,e,tp)
	return c:IsCanHaveCounter(0x1) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 怪兽②发动检查与操作信息设置：检查自己怪兽区有空位且卡组存在满足spfilter2条件的怪兽
function c66104644.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组是否存在至少1只满足spfilter2条件的怪兽
		and Duel.IsExistingMatchingCard(c66104644.spfilter2,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置当前连锁从自己卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 怪兽②效果处理：从自己卡组选择1只满足条件的怪兽表侧表示特殊召唤到自己场上
function c66104644.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组选择1只满足spfilter2条件的怪兽并取出第一张
	local tc=Duel.SelectMatchingCard(tp,c66104644.spfilter2,tp,LOCATION_DECK,0,1,1,nil,e,tp):GetFirst()
	if tc then
		-- 将选中的怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 怪兽③发动条件：这张卡原本在怪兽区域且当前为表侧表示（被破坏送去额外卡组等）
function c66104644.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- 怪兽③发动检查：确认自己至少有一侧灵摆区域空着
function c66104644.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己0号或1号灵摆区域是否至少有一个可用空位
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
-- 怪兽③效果处理：将与效果有联系的这张卡表侧表示放置到自己灵摆区域，若有记录的指示物数量则重新放置相应数量的魔力指示物
function c66104644.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=e:GetLabel()
	-- 检查这张卡是否与当前效果有联系，并将其表侧表示移动至自己灵摆区域且立刻适用效果
	if c:IsRelateToEffect(e) and Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
		and ct>0 then
		c:AddCounter(0x1,ct)
	end
end
-- 离场前预处理：将这张卡当前持有的魔力指示物数量存入e6的Label中，供怪兽③效果处理时还原
function c66104644.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetLabelObject():SetLabel(e:GetHandler():GetCounter(0x1))
end
