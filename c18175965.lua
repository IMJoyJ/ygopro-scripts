--ガーディアン・デスサイス
-- 效果：
-- 这张卡不能通常召唤，用这张卡的效果才能特殊召唤。
-- ①：「守护者·艾托斯」被战斗·效果破坏送去自己墓地的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡特殊召唤成功时才能发动。从卡组把1张「死神的大镰-断魂」给这张卡装备。
-- ③：只要这张卡在怪兽区域存在，自己不能召唤·特殊召唤。
-- ④：这张卡从场上送去墓地的场合发动。把1张手卡送去墓地，这张卡从墓地特殊召唤。
function c18175965.initial_effect(c)
	-- 记录此卡文本中记载了卡名「守护者·艾托斯」（34022290）和「死神的大镰-断魂」（81954378）
	aux.AddCodeList(c,34022290,81954378)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤，用这张卡的效果才能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- 这张卡不能通常召唤
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_CANNOT_SUMMON)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_CANNOT_MSET)
	c:RegisterEffect(e3)
	-- ①：「守护者·艾托斯」被战斗·效果破坏送去自己墓地的场合才能发动。这张卡从手卡特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(18175965,0))  --"特殊召唤"
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetRange(LOCATION_HAND)
	e4:SetCondition(c18175965.spcon)
	e4:SetTarget(c18175965.sptg)
	e4:SetOperation(c18175965.spop)
	c:RegisterEffect(e4)
	-- ②：这张卡特殊召唤成功时才能发动。从卡组把1张「死神的大镰-断魂」给这张卡装备。（真实脚本缺陷 YGO382：c18175965.filter 缺少 not c:IsForbidden() 校验，被「禁止令」宣言的「死神的大镰-断魂」仍会被错误装备上场）
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(18175965,1))  --"装备"
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e5:SetCode(EVENT_SPSUMMON_SUCCESS)
	e5:SetTarget(c18175965.eqtg)
	e5:SetOperation(c18175965.eqop)
	c:RegisterEffect(e5)
	-- ③：只要这张卡在怪兽区域存在，自己不能召唤·特殊召唤。
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_FIELD)
	e6:SetRange(LOCATION_MZONE)
	e6:SetCode(EFFECT_CANNOT_SUMMON)
	e6:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e6:SetTargetRange(1,0)
	c:RegisterEffect(e6)
	local e7=e6:Clone()
	e7:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	c:RegisterEffect(e7)
	-- ④：这张卡从场上送去墓地的场合发动。把1张手卡送去墓地，这张卡从墓地特殊召唤。（真实脚本缺陷 YGO402：e8 的 SetCategory 漏写 +CATEGORY_TOGRAVE，与 sptg2/spop2 的送墓操作不符）
	local e8=Effect.CreateEffect(c)
	e8:SetDescription(aux.Stringid(18175965,2))  --"特殊召唤"
	e8:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e8:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e8:SetCode(EVENT_TO_GRAVE)
	e8:SetCondition(c18175965.spcon2)
	e8:SetTarget(c18175965.sptg2)
	e8:SetOperation(c18175965.spop2)
	c:RegisterEffect(e8)
end
-- 过滤函数：筛选曾经和现在都在自己控制下、表侧表示、因战斗或效果被破坏的「守护者·艾托斯」（34022290）
function c18175965.cfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsPreviousControler(tp)
		and c:IsReason(REASON_BATTLE+REASON_EFFECT) and c:IsReason(REASON_DESTROY) and c:IsCode(34022290)
end
-- ①效果发动条件：被送去墓地的卡组中存在满足 cfilter 条件的「守护者·艾托斯」
function c18175965.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c18175965.cfilter,1,nil,tp)
end
-- ①效果目标检查：确认自己怪兽区有空位，且自身可无视召唤条件与苏生限制进行特殊召唤
function c18175965.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,true) end
	-- 登记特殊召唤自身的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：若自身仍与效果相关联，无视召唤条件与苏生限制在自己场上表侧表示特殊召唤，并标记完成正规召唤手续
function c18175965.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将自身无视召唤条件与苏生限制表侧表示特殊召唤到自己场上，并判断是否成功
	if Duel.SpecialSummon(c,0,tp,tp,true,true,POS_FACEUP)~=0 then
		c:CompleteProcedure()
	end
end
-- 过滤函数：筛选卡组中的「死神的大镰-断魂」（81954378）且可装备给 ec（真实脚本缺陷 YGO382：缺少 not c:IsForbidden() 校验，CheckEquipTarget 不检 STATUS_FORBIDDEN）
function c18175965.filter(c,ec)
	return c:IsCode(81954378) and c:CheckEquipTarget(ec)
end
-- ②效果目标检查：确认自己魔陷区有空位，且卡组存在满足 filter 条件可装备给自身的「死神的大镰-断魂」
function c18175965.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查卡组中是否存在可装备给自身的「死神的大镰-断魂」
		and Duel.IsExistingMatchingCard(c18175965.filter,tp,LOCATION_DECK,0,1,nil,e:GetHandler()) end
end
-- ②效果处理：确认魔陷区有空位且自身仍表侧在场并与效果相关联后，从卡组选1张「死神的大镰-断魂」装备给自身（真实脚本缺陷 YGO382：filter 缺少 not c:IsForbidden()，调用 Duel.Equip 前未排除被禁止的卡）
function c18175965.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若魔陷区无空位、自身变成里侧表示或与效果失去关联，则终止处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 向自己玩家发送提示：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己卡组选择1张满足 filter 条件的「死神的大镰-断魂」
	local g=Duel.SelectMatchingCard(tp,c18175965.filter,tp,LOCATION_DECK,0,1,1,nil,c)
	if g:GetCount()>0 then
		-- 将选中的「死神的大镰-断魂」装备给自身（真实脚本缺陷 YGO382：ocgcore 的 field::equip 与 CheckEquipTarget 均不校验 STATUS_FORBIDDEN，当该卡被「禁止令」宣言时仍会违反裁定 fid=14185/14310 强行装备上场，应在 filter 中补充 not c:IsForbidden()）
		Duel.Equip(tp,g:GetFirst(),c)
	end
end
-- ④效果发动条件：自身从场上被送去墓地
function c18175965.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- ④效果目标设置：必发效果始终返回 true，并登记特殊召唤自身和将自己1张手卡送去墓地的操作信息
function c18175965.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记特殊召唤自身的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	-- 登记从自己手卡把1张卡送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)
end
-- ④效果处理：选自己1张手卡送去墓地，若成功进入墓地且自身仍在连锁关联中，则无视召唤条件将自身从墓地特殊召唤（真实脚本缺陷 YGO402：注册 e8 时 SetCategory 漏写 +CATEGORY_TOGRAVE，影响依赖 Effect.IsHasCategory 的效果判定）
function c18175965.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己手卡中所有可以送去墓地的卡
	local hg=Duel.GetMatchingGroup(Card.IsAbleToGrave,tp,LOCATION_HAND,0,nil)
	if hg:GetCount()==0 then return end
	-- 向自己玩家发送提示：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local sg=hg:Select(tp,1,1,nil)
	-- 将选中的手卡因效果送去墓地，并确认其确实已进入墓地（真实脚本缺陷 YGO402：发动型效果 e8 调用了 Duel.SendtoGrave 且 sptg2 已登记 CATEGORY_TOGRAVE，但 e8:SetCategory 未包含 CATEGORY_TOGRAVE）
	if Duel.SendtoGrave(sg,REASON_EFFECT)>0 and sg:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE) then
		local c=e:GetHandler()
		if c:IsRelateToChain() then
			-- 无视召唤条件（保留苏生限制校验）将自身从墓地以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)
		end
	end
end
