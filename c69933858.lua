--ギルフォード・ザ・レジェンド
-- 效果：
-- 这张卡不能特殊召唤。这张卡召唤成功时，可以把自己墓地存在的装备卡尽可能装备到自己场上的战士族怪兽上。
function c69933858.initial_effect(c)
	-- 这张卡不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- 这张卡召唤成功时，可以把自己墓地存在的装备卡尽可能装备到自己场上的战士族怪兽上。（真实缺陷：第 33 行 YGO384 的 SetOperationInfo 第 6 参误写为 0；第 47 行 YGO382 缺少 not c:IsForbidden() 校验）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69933858,0))  --"装备"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetTarget(c69933858.target)
	e2:SetOperation(c69933858.operation)
	c:RegisterEffect(e2)
end
-- 过滤自己场上的表侧表示战士族怪兽
function c69933858.efilter(c)
	return c:IsFaceup() and c:IsRace(RACE_WARRIOR)
end
-- 过滤自己墓地中的装备卡，且在候选战士族怪兽组 g 中至少存在1只合法装备对象
function c69933858.eqfilter(c,g)
	return c:IsType(TYPE_EQUIP) and g:IsExists(c69933858.eqcheck,1,nil,c)
end
-- 检查装备卡 ec 是否可以合法装备给怪兽 c
function c69933858.eqcheck(c,ec)
	return ec:CheckEquipTarget(c)
end
-- 效果目标函数：检查魔陷区空位及墓地是否存在可装备给自己场上战士族怪兽的装备卡（真实缺陷 YGO384：第 33 行 SetOperationInfo 第 6 参数误写为 0）
function c69933858.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 检查自己魔法与陷阱区域是否至少有1个空位
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return false end
		-- 获取自己场上所有表侧表示的战士族怪兽组 g
		local g=Duel.GetMatchingGroup(c69933858.efilter,tp,LOCATION_MZONE,0,nil)
		-- 检查自己墓地中是否存在至少1张能装备给 g 中某只怪兽的装备卡
		return Duel.IsExistingMatchingCard(c69933858.eqfilter,tp,LOCATION_GRAVE,0,1,nil,g)
	end
	-- 【真实脚本缺陷 YGO384】`Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)` 的第 6 参数误写为 `0` 而非 `LOCATION_GRAVE`。王家长眠之谷（c47355498）检测 CATEGORY_LEAVE_GRAVE 时严格校验第 6 参数等于 LOCATION_GRAVE，写成 0 会导致该操作信息成为死代码、无法正确触发相关判定。修复：改为 `Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE)`。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
end
-- 效果结算函数：按魔陷区空位数与墓地可用装备卡数的较小值循环选择装备卡与合法战士族怪兽逐一装备，最后统一触发 EquipComplete（真实缺陷 YGO382：缺少 not c:IsForbidden() 校验）
function c69933858.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己魔法与陷阱区域当前可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if ft<=0 then return end
	-- 重新获取结算时自己场上所有表侧表示战士族怪兽组 g
	local g=Duel.GetMatchingGroup(c69933858.efilter,tp,LOCATION_MZONE,0,nil)
	-- 重新获取结算时墓地中满足 eqfilter 的装备卡组 eq
	local eq=Duel.GetMatchingGroup(c69933858.eqfilter,tp,LOCATION_GRAVE,0,nil,g)
	if ft>eq:GetCount() then ft=eq:GetCount() end
	if ft==0 then return end
	for i=1,ft do
		-- 向自己提示“请选择装备魔法卡”
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(69933858,1))  --"请选择装备魔法卡"
		local ec=eq:Select(tp,1,1,nil):GetFirst()
		eq:RemoveCard(ec)
		local tc=g:FilterSelect(tp,c69933858.eqcheck,1,1,nil,ec):GetFirst()
		-- 【真实脚本缺陷 YGO382】此处调用 `Duel.Equip(tp,ec,tc,true,true)` 将墓地（场外）装备卡置入场上装备，但 `eqfilter` 缺少 `not c:IsForbidden()` 校验。依据 ocgcore/operations.cpp 的 `field::equip` 源码，引擎不会拦截 `STATUS_FORBIDDEN` 状态（`CheckEquipTarget` 同样不检），违背禁止令相关裁定（fid=14185/14310）。修复：在 `eqfilter` 中增加 `and not c:IsForbidden()`。
		Duel.Equip(tp,ec,tc,true,true)
	end
	-- 在分步装备循环结束后统一触发所有装备相关的时点事件
	Duel.EquipComplete()
end
