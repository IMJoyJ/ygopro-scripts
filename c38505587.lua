--マシマシュマロン
-- 效果：
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：对方回合，自己场上有「光之黄金柜」存在的场合才能发动。这张卡从手卡特殊召唤。
-- ②：只要自己场上有「光之黄金柜」存在，这张卡不会被战斗破坏，对方怪兽不能选择其他怪兽作为攻击对象。
-- ③：这张卡被效果破坏的场合才能发动。除这张卡外的自己的手卡·卡组·墓地·除外状态的1只「增量棉花糖」特殊召唤，给与对方1000伤害。
local s,id,o=GetID()
-- 初始化卡片「增量棉花糖」：登记「光之黄金柜」记述并注册②战斗破坏抗性与攻击对象限制、①对方回合手卡特召及③被效果破坏后特召同名怪兽并烧血的4个效果（注意：e4存在缺少CATEGORY_DAMAGE的脚本缺陷，详见对应注释）
function s.initial_effect(c)
	-- 向卡片代码列表登记「光之黄金柜」（79791878），表明本卡效果文本中记述有「光之黄金柜」
	aux.AddCodeList(c,79791878)
	-- ②：只要自己场上有「光之黄金柜」存在，这张卡不会被战斗破坏
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetCondition(s.indescon)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- ②：只要自己场上有「光之黄金柜」存在，对方怪兽不能选择其他怪兽作为攻击对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
	e2:SetCondition(s.indescon)
	e2:SetValue(s.atlimit)
	c:RegisterEffect(e2)
	-- 这个卡名的①的效果1回合能使用1次。①：对方回合，自己场上有「光之黄金柜」存在的场合才能发动。这张卡从手卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))  --"这张卡特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_HAND)
	e3:SetCountLimit(1,id)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	-- 这个卡名的③的效果1回合能使用1次。③：这张卡被效果破坏的场合才能发动。除这张卡外的自己的手卡·卡组·墓地·除外状态的1只「增量棉花糖」特殊召唤，给与对方1000伤害。（脚本缺陷[YGO402]：e4仅设置了CATEGORY_SPECIAL_SUMMON，漏设CATEGORY_DAMAGE，且sptg2中也未调用SetOperationInfo登记CATEGORY_DAMAGE）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"特殊召唤「增量棉花糖」"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCode(EVENT_DESTROYED)
	e4:SetCountLimit(1,id+o)
	e4:SetCondition(s.spcon2)
	e4:SetTarget(s.sptg2)
	e4:SetOperation(s.spop2)
	c:RegisterEffect(e4)
end
-- 定义筛选函数s.indesfilter：检查卡c是否为表侧表示的「光之黄金柜」（79791878）
function s.indesfilter(c)
	return c:IsFaceup() and c:IsCode(79791878)
end
-- 定义②效果的适用条件函数s.indescon：检查自己场上是否存在至少1张表侧表示的「光之黄金柜」
function s.indescon(e)
	-- 检查效果控制者（e:GetHandlerPlayer()）自己场上是否存在至少1张满足s.indesfilter的表侧表示「光之黄金柜」
	return Duel.IsExistingMatchingCard(s.indesfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end
-- 定义攻击目标限制函数s.atlimit：返回目标怪兽c不是本卡自身，使对方怪兽不能选择本卡以外的其他怪兽作为攻击对象
function s.atlimit(e,c)
	return c~=e:GetHandler()
end
-- 定义①效果的发动条件函数s.spcon：自己场上有表侧表示的「光之黄金柜」存在且当前为对方回合时返回true
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上是否存在表侧表示的「光之黄金柜」，且当前回合玩家不等于自己（即处于对方回合）
	return Duel.IsExistingMatchingCard(s.indesfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil) and Duel.GetTurnPlayer()~=tp
end
-- 定义①效果的Target函数s.sptg：在chk==0时检查本卡能否特殊召唤且自己主要怪兽区有空位
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己主要怪兽区可用空格数是否大于0
		and Duel.GetMZoneCount(tp)>0 end
	-- 登记当前连锁的特殊召唤操作信息，对象为本卡自身（数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 定义①效果的Operation函数s.spop：若本卡仍与效果e保持联系，则将其特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将手卡的本卡以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
-- 定义③效果的发动条件函数s.spcon2：检查本卡是否因效果原因（REASON_EFFECT）被破坏
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_EFFECT)
end
-- 定义③效果的筛选函数s.spfilter2：检查卡c是否为卡名「增量棉花糖」（id）、可以被特殊召唤，且位于手卡/卡组或处于表侧表示（用于排除里侧除外卡）
function s.spfilter2(c,e,tp)
	return c:IsCode(id) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and (c:IsLocation(LOCATION_HAND+LOCATION_DECK) or c:IsFaceup())
end
-- 定义③效果的Target函数s.sptg2：在chk==0时检查自己怪兽区有空位且手卡·卡组·墓地·除外区存在除本卡外满足s.spfilter2的怪兽（脚本缺陷：未调用Duel.SetOperationInfo登记CATEGORY_DAMAGE）
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 检查自己主要怪兽区可用空格数是否大于0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡·卡组·墓地·除外状态中是否存在至少1只除本卡自身外满足s.spfilter2条件的「增量棉花糖」
		and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,e:GetHandler(),e,tp) end
	-- 登记当前连锁的特殊召唤操作信息：预计从自己手卡·卡组·墓地·除外区特殊召唤1只怪兽（此处漏登记CATEGORY_DAMAGE操作信息，对应e4缺少CATEGORY_DAMAGE）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
end
-- 定义③效果的Operation函数s.spop2：若有怪兽区空位，从手卡·卡组·墓地·除外区选1只除本卡外的「增量棉花糖」特召，成功时给与对方1000效果伤害（脚本缺陷[YGO402]：调用了Duel.Damage但e4未设置CATEGORY_DAMAGE）
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己主要怪兽区是否还有空位，若无则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己手卡·卡组·墓地·除外区（经aux.NecroValleyFilter过滤墓地王谷限制）中选择1只除本卡外的「增量棉花糖」
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter2),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,e:GetHandler(),e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上，并检查是否至少成功特殊召唤1只
		if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
			-- [确认缺陷/YGO402] 给与对方1000点效果伤害。错误原因：效果e4的SetCategory仅包含CATEGORY_SPECIAL_SUMMON，缺少CATEGORY_DAMAGE，且s.sptg2中也漏了Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)。实战影响：依赖effect:IsHasCategory(CATEGORY_DAMAGE)或Duel.GetOperationInfo检测伤害效果的卡片（如部分对应效果伤害的连锁/抗性效果）无法正确识别本效果。正确思路：将e4改为SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE)并在s.sptg2中补充CATEGORY_DAMAGE的SetOperationInfo。
			Duel.Damage(1-tp,1000,REASON_EFFECT)
		end
	end
end
