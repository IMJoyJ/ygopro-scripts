--フリントロック
-- 效果：
-- 场上有表侧表示的「打火石」存在的场合，可以给这张卡装备。这个效果1回合只能使用1次。此外，可以把这张卡装备的1张「打火石」给场上存在的1只表侧表示怪兽装备。这张卡可以装备的「打火石」最多1张。只要这张卡有「打火石」装备，这张卡不受「打火石」的效果影响，并且不会被战斗破坏。
function c83812099.initial_effect(c)
	-- 场上有表侧表示的「打火石」存在的场合，可以给这张卡装备。这个效果1回合只能使用1次。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(83812099,0))  --"装备给这张卡"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c83812099.eqcon1)
	e1:SetTarget(c83812099.eqtg1)
	e1:SetOperation(c83812099.eqop1)
	c:RegisterEffect(e1)
	-- 此外，可以把这张卡装备的1张「打火石」给场上存在的1只表侧表示怪兽装备。（注意脚本缺陷：c83812099.eqtg2 的 chkc 缺少自身排除且未防 eqc 为空，c83812099.eqop2 缺少 tc 关联及表侧校验，详见第 57、66 行注释）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(83812099,1))  --"装备转移"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c83812099.eqcon2)
	e2:SetTarget(c83812099.eqtg2)
	e2:SetOperation(c83812099.eqop2)
	c:RegisterEffect(e2)
	-- 只要这张卡有「打火石」装备，这张卡不受「打火石」的效果影响，并且不会被战斗破坏。（提示：本脚本仅实现了战斗破坏抗性，未在此处注册针对「打火石」75560629 的 EFFECT_IMMUNE_EFFECT，需确认是否由「打火石」脚本端代为处理）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e3:SetCondition(c83812099.eqcon2)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件：检查这张卡当前未装备「打火石」（75560629），体现「这张卡可以装备的打火石最多1张」。
function c83812099.eqcon1(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():GetEquipGroup():IsExists(Card.IsCode,1,nil,75560629)
end
-- ①效果的过滤条件：筛选魔陷区表侧表示的「打火石」且能以这张卡为装备对象的卡。
function c83812099.filter1(c,ec)
	return c:IsFaceup() and c:IsCode(75560629) and c:CheckEquipTarget(ec)
end
-- ①效果的目标检查：确认双方魔陷区存在满足条件的表侧表示「打火石」。
function c83812099.eqtg1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方魔法与陷阱区域是否存在至少1张可装备给这张卡的表侧表示「打火石」。
	if chk==0 then return Duel.IsExistingMatchingCard(c83812099.filter1,tp,LOCATION_SZONE,LOCATION_SZONE,1,nil,e:GetHandler()) end
end
-- ①效果的处理：确认自身仍在场上表侧表示且关联本效果后，从双方魔陷区选1张表侧表示的「打火石」装备给这张卡。
function c83812099.eqop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	-- 提示自己玩家选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从双方魔法与陷阱区域选择1张可装备给这张卡的表侧表示「打火石」。
	local g=Duel.SelectMatchingCard(tp,c83812099.filter1,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,nil,c)
	local eqc=g:GetFirst()
	if eqc then
		-- 将选中的「打火石」装备给这张卡。
		Duel.Equip(tp,eqc,c)
	end
end
-- ②及③效果的条件：检查这张卡当前是否已装备「打火石」（75560629）。
function c83812099.eqcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetEquipGroup():IsExists(Card.IsCode,1,nil,75560629)
end
-- ②效果的对象过滤：必须是表侧表示怪兽，且该「打火石」能以其为正确装备对象。
function c83812099.filter2(c,eqc)
	return c:IsFaceup() and eqc:CheckEquipTarget(c)
end
-- ②效果的取对象逻辑：获取自身装备的「打火石」，并从双方怪兽区选择自身以外的1只表侧表示怪兽作为对象。（注意脚本缺陷：if chkc 分支缺少 chkc~=e:GetHandler() 排除自身，详见第 57 行注释）
function c83812099.eqtg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local eqc=e:GetHandler():GetEquipGroup():Filter(Card.IsCode,nil,75560629):GetFirst()
	-- 【脚本缺陷 YGO304】对象转移校验 `if chkc then` 缺少自身排除（chkc~=e:GetHandler()），与下方 Duel.IsExistingTarget/Duel.SelectTarget 排除自身不一致；面对「暗迁士 黑曜虫」等转移对象效果时，可能错误地将对象转移至火石战机自身。此外，若连锁中 eqc 已离场为 nil，直接调用 filter2 内的 eqc:CheckEquipTarget 会触发 nil 索引报错。正确思路：补充 eqc and chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c83812099.filter2(chkc,eqc) end
	-- 检查双方怪兽区是否存在至少1只除这张卡自身外的合法表侧表示怪兽。
	if chk==0 then return Duel.IsExistingTarget(c83812099.filter2,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler(),eqc) end
	-- 提示自己玩家选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从双方怪兽区选择1只除这张卡自身外的表侧表示怪兽作为本次转移装备的对象。
	Duel.SelectTarget(tp,c83812099.filter2,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler(),eqc)
end
-- ②效果的处理：取得对象怪兽和自身装备的「打火石」，将「打火石」改装备给对象怪兽。（注意脚本缺陷：缺少 tc 关联及表侧检查，详见第 66 行注释）
function c83812099.eqop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的目标怪兽。
	local tc=Duel.GetFirstTarget()
	local eqc=e:GetHandler():GetEquipGroup():Filter(Card.IsCode,nil,75560629):GetFirst()
	if eqc then
		-- 把「打火石」转移装备给目标怪兽 tc。【脚本缺陷 YGO351】发动型取对象效果获取 Duel.GetFirstTarget()（tc）后，结算时未检查 tc and tc:IsRelateToEffect(e) 以及 tc:IsFaceup()，直接执行 Duel.Equip(tp,eqc,tc)。若对象在连锁结算前离场、变为里侧或失去关联，仍会强行调用 Equip（可能导致「打火石」被错误送墓等非预期结果，若 tc 为 nil 还会引发错误）。正确思路：改为 if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and eqc then Duel.Equip(tp,eqc,tc) end。
		Duel.Equip(tp,eqc,tc)
	end
end
