--光と闇の洗礼
-- 效果：
-- ①：把自己场上1只「黑魔术师」解放才能发动。从自己的手卡·卡组·墓地选1只「混沌之黑魔术师」特殊召唤。
function c69542930.initial_effect(c)
	-- 登记卡片记述关联：表明本卡文本记载了「黑魔术师」（46986414）
	aux.AddCodeList(c,46986414)
	-- ①：把自己场上1只「黑魔术师」解放才能发动。从自己的手卡·卡组·墓地选1只「混沌之黑魔术师」特殊召唤。（真实缺陷 YGO355：target 第 24 行用 GetLocationCount(tp,LOCATION_MZONE)>-1 校验空位，未排除解放额外怪兽区 EMZ 怪兽不腾出主怪区的情况，详见第 24 行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c69542930.cost)
	e1:SetTarget(c69542930.target)
	e1:SetOperation(c69542930.activate)
	c:RegisterEffect(e1)
end
-- 发动代价：检查并选择解放自己场上1只「黑魔术师」（46986414）
function c69542930.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己场上是否存在至少1只可解放的「黑魔术师」（46986414）
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsCode,1,nil,46986414) end
	-- 让自己选择自己场上1只可解放的「黑魔术师」（46986414）
	local g=Duel.SelectReleaseGroup(tp,Card.IsCode,1,1,nil,46986414)
	-- 以代价原因解放所选的「黑魔术师」
	Duel.Release(g,REASON_COST)
end
-- 过滤卡名为「混沌之黑魔术师」（40737112）且能被本效果正常特殊召唤的怪兽
function c69542930.filter(c,e,tp)
	return c:IsCode(40737112) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果目标函数：检查怪兽区空位及手卡·卡组·墓地是否存在可特殊召唤的「混沌之黑魔术师」（真实缺陷 YGO355：未用 GetMZoneCount 精确校验解放后主怪区空位）
function c69542930.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 【真实脚本缺陷 YGO355】Cost 通过 CheckReleaseGroup/SelectReleaseGroup 可能选中位于额外怪兽区（EMZ）的「黑魔术师」（如拷贝卡名的融合/连接/超量怪兽）。此处使用 `Duel.GetLocationCount(tp,LOCATION_MZONE)>-1` 会在主怪区已满（5格全占，返回 0）时误判为 `0>-1` 成立，但解放 EMZ 怪兽并不会腾出主怪区，导致结算时第 29 行直接 return 空发。修复思路：将空位校验并入解放过滤器中，改用 `Duel.GetMZoneCount(tp,c)>0`。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 检查自己手卡·卡组·墓地（0x13 = LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE）中是否存在至少1只满足条件的「混沌之黑魔术师」
		and Duel.IsExistingMatchingCard(c69542930.filter,tp,0x13,0,1,nil,e,tp) end
	-- 登记连锁操作信息：预计从自己手卡·卡组·墓地（0x13）特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0x13)
end
-- 效果结算函数：确认主怪区有空位后，从手卡·卡组·墓地选择1只符合条件且不受王谷限制的「混沌之黑魔术师」表侧表示特殊召唤
function c69542930.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时检查自己主要怪兽区仍有可用空位，否则中止特殊召唤
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己提示“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在手卡·卡组·墓地（0x13）中选择1只满足 filter 且通过王家长眠之谷校验的「混沌之黑魔术师」
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c69542930.filter),tp,0x13,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选的「混沌之黑魔术师」以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
