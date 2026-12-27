--青き眼の乙女
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：场上的表侧表示的这张卡成为效果的对象时才能发动。从自己的手卡·卡组·墓地选1只「青眼白龙」特殊召唤。
-- ②：这张卡被选择作为攻击对象时才能发动。那次攻击无效，这张卡的表示形式变更。那之后，可以从自己的手卡·卡组·墓地选1只「青眼白龙」特殊召唤。
function c88241506.initial_effect(c)
	-- 登记卡名关联信息：记录本卡文本记载了「青眼白龙」（89631139）
	aux.AddCodeList(c,89631139)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。②：这张卡被选择作为攻击对象时才能发动。那次攻击无效，这张卡的表示形式变更。那之后，可以从自己的手卡·卡组·墓地选1只「青眼白龙」特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(88241506,0))  --"攻击无效"
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BE_BATTLE_TARGET)
	e1:SetCountLimit(1,88241506)
	e1:SetTarget(c88241506.natg)
	e1:SetOperation(c88241506.naop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：场上的表侧表示的这张卡成为效果的对象时才能发动。从自己的手卡·卡组·墓地选1只「青眼白龙」特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(88241506,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_BECOME_TARGET)
	e2:SetCountLimit(1,88241506)
	e2:SetCondition(c88241506.spcon)
	e2:SetTarget(c88241506.sptg)
	e2:SetOperation(c88241506.spop)
	c:RegisterEffect(e2)
end
-- 过滤条件函数：筛选卡名为「青眼白龙」（89631139）且可以被本效果正常特殊召唤的怪兽
function c88241506.spfilter(c,e,tp)
	return c:IsCode(89631139) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果发动时检查与信息声明：无额外发动前提，仅声明改变自身表示形式的操作信息
function c88241506.natg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明变更表示形式的操作信息（目标为自身 1 张卡）；【关联缺陷】此处未补充从墓地特殊召唤的 SetOperationInfo
	Duel.SetOperationInfo(0,CATEGORY_POSITION,e:GetHandler(),1,0,0)
end
-- ②效果处理函数：使攻击无效并变更自身表示形式，那之后可从手卡·卡组·墓地选 1 只「青眼白龙」特殊召唤
function c88241506.naop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 使该次攻击无效，并确认自身仍与效果 e 保持联系（仍在场上）
	if Duel.NegateAttack() and c:IsRelateToEffect(e) then
		-- 变更自身表示形式（表侧攻击/里侧攻击转为表侧守备，表侧守备/里侧守备转为表侧攻击）
		Duel.ChangePosition(c,POS_FACEUP_DEFENSE,POS_FACEUP_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)
		-- 若自己怪兽区没有空位，则直接结束处理
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 获取手卡·卡组·墓地中受王家长眠之谷（NecroValleyFilter）约束且满足条件的「青眼白龙」卡片组
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c88241506.spfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp)
		-- 若存在可选的「青眼白龙」，则询问玩家是否将其特殊召唤
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(88241506,2)) then  --"是否要选择「青眼白龙」特殊召唤？"
			-- 插入中断处理（BreakEffect），使「攻击无效与变更表示形式」和「特殊召唤」视为不同时处理
			Duel.BreakEffect()
			-- 发送选择提示：请选择要特殊召唤的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local g1=g:Select(tp,1,1,nil)
			-- 【真实脚本缺陷 / YGO265】②效果处理中包含非取对象从墓地特殊召唤「青眼白龙」，但效果 e1 未声明 CATEGORY_GRAVE_SPSUMMON，且 natg 未通过 SetOperationInfo 标注 LOCATION_GRAVE；实际会导致《屋敷童》《闭锁世界的冥神》等针对墓地特招的卡片无法连锁发动（官方 FAQ fid=23215 明确列明「青き眼の乙女」①②均属此类）。正确做法：在 e1:SetCategory 中补充 CATEGORY_GRAVE_SPSUMMON，并在 natg 中补充对应 LOCATION_GRAVE 的 SetOperationInfo
			Duel.SpecialSummon(g1,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- ①效果发动条件：事件对象卡片组 eg 中包含这张卡本身
function c88241506.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsContains(e:GetHandler())
end
-- ①效果发动检查：确认自己怪兽区有空位，且手卡·卡组·墓地存在可特殊召唤的「青眼白龙」
function c88241506.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区可用格数大于 0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查手卡·卡组·墓地中至少存在 1 只符合 spfilter 条件的「青眼白龙」
		and Duel.IsExistingMatchingCard(c88241506.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 声明当前连锁的操作信息：将从手卡·卡组·墓地特殊召唤 1 只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end
-- ①效果处理函数：确认有空位后，从手卡·卡组·墓地选择 1 只「青眼白龙」以表侧表示特殊召唤
function c88241506.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时若怪兽区无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从手卡·卡组·墓地中选择 1 只受王家长眠之谷约束且符合 spfilter 条件的「青眼白龙」
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c88241506.spfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「青眼白龙」以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
