--神聖騎士王アルトリウス
-- 效果：
-- 5星「圣骑士」怪兽×2
-- ①：这张卡超量召唤成功时，以自己墓地的「圣剑」装备魔法卡最多3种类为对象才能发动。作为对象的卡给这张卡装备。
-- ②：1回合1次，把这张卡1个超量素材取除，以这张卡以外的场上1只怪兽为对象才能发动。那只怪兽破坏。
-- ③：这张卡从场上送去墓地的场合，以自己墓地1只4星以上的「圣骑士」怪兽为对象才能发动。那只怪兽特殊召唤。
function c10613952.initial_effect(c)
	-- 设置超量召唤手续：以2只5星「圣骑士」(0x107a)怪兽为超量素材
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x107a),5,2)
	c:EnableReviveLimit()
	-- ①：这张卡超量召唤成功时，以自己墓地的「圣剑」装备魔法卡最多3种类为对象才能发动。作为对象的卡给这张卡装备。（注：operation中Duel.Equip缺少IsForbidden校验）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(10613952,0))  --"装备"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c10613952.condition)
	e1:SetTarget(c10613952.target)
	e1:SetOperation(c10613952.operation)
	c:RegisterEffect(e1)
	-- ②：1回合1次，把这张卡1个超量素材取除，以这张卡以外的场上1只怪兽为对象才能发动。那只怪兽破坏。（注：destg的chkc分支缺少排除自身校验）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(10613952,1))  --"破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCost(c10613952.descost)
	e2:SetTarget(c10613952.destg)
	e2:SetOperation(c10613952.desop)
	c:RegisterEffect(e2)
	-- ③：这张卡从场上送去墓地的场合，以自己墓地1只4星以上的「圣骑士」怪兽为对象才能发动。那只怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(10613952,2))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c10613952.spcon)
	e3:SetTarget(c10613952.sptg)
	e3:SetOperation(c10613952.spop)
	c:RegisterEffect(e3)
end
-- ①发动条件：这张卡是以超量召唤(SUMMON_TYPE_XYZ)方式特殊召唤成功的
function c10613952.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- ①过滤条件：「圣剑」(0x207a)卡、可作为对象、满足场上唯一性检查且可装备给ec（注：缺少not c:IsForbidden()校验）
function c10613952.filter(c,e,tp,ec)
	return c:IsSetCard(0x207a) and c:IsCanBeEffectTarget(e) and c:CheckUniqueOnField(tp) and c:CheckEquipTarget(ec)
end
-- ①取对象校验与发动前检查：确认chkc位于自己墓地且满足filter条件，魔陷区有空位且墓地存在合法对象
function c10613952.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c10613952.filter(chkc,e,tp,e:GetHandler()) end
	-- 检查自己魔陷区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地是否存在至少1张满足filter条件的「圣剑」装备魔法卡
		and Duel.IsExistingMatchingCard(c10613952.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp,e:GetHandler()) end
	-- 获取自己魔陷区当前可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	-- 获取自己墓地所有满足filter条件的「圣剑」卡组
	local g=Duel.GetMatchingGroup(c10613952.filter,tp,LOCATION_GRAVE,0,nil,e,tp,e:GetHandler())
	-- 向tp发送选择提示消息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让tp从候选组中选择1至min(ft,3)张卡名互不相同的「圣剑」卡(aux.dncheck)
	local g1=g:SelectSubGroup(tp,aux.dncheck,false,1,math.min(ft,3))
	-- 将选中的卡片组g1设为当前连锁的对象
	Duel.SetTargetCard(g1)
	-- 设置操作信息：预计离开墓地(CATEGORY_LEAVE_GRAVE)的对象为g1
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g1,g1:GetCount(),0,0)
end
-- ①效果处理：确认魔陷区空位足够且自身表侧并仍与效果关联后，依次将对象卡装备给自身并调用EquipComplete（缺陷：缺少not tc:IsForbidden()校验）
function c10613952.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己魔陷区当前可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	-- 从连锁对象中筛选出仍然与效果e关联的卡片
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if ft<g:GetCount() then return end
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	local tc=g:GetFirst()
	while tc do
		-- 分步将对象卡tc装备给自身c(is_step=true)；【缺陷/YGO382】filter与此处均缺少not tc:IsForbidden()校验，ocgcore field::equip不检查STATUS_FORBIDDEN，受《禁止令》等影响时仍可能将禁止卡从墓地置入场上装备，违背裁定fid=14185/14310
		Duel.Equip(tp,tc,c,true,true)
		tc=g:GetNext()
	end
	-- 结束分步装备并统一触发装备完成时点
	Duel.EquipComplete()
end
-- ②发动代价：检查并取除这张卡的1个超量素材
function c10613952.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②取对象校验与发动前检查：选择自身以外的场上1只怪兽为对象并上报破坏信息（缺陷：第76行chkc校验缺少排除自身）
function c10613952.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷/YGO304】对象转移校验缺少排除自身（应为chkc:IsLocation(LOCATION_MZONE) and chkc~=e:GetHandler()），与下方IsExistingTarget/SelectTarget排除自身不一致；被《暗迁士》等转对象效果影响时可能将破坏对象转移至本卡自身
	if chkc then return chkc:IsLocation(LOCATION_MZONE) end
	-- 发动前检查：确认场上是否存在至少1只除自身以外的怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 向tp发送选择提示消息：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让tp选择场上除自身以外的1只怪兽作为对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler())
	-- 设置操作信息：将对象怪兽g破坏(CATEGORY_DESTROY)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果处理：若对象仍与效果关联则将其破坏
function c10613952.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的怪兽对象
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因(REASON_EFFECT)破坏对象怪兽tc
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- ③发动条件：这张卡送去墓地前的位置在场上(LOCATION_ONFIELD)
function c10613952.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- ③特殊召唤过滤条件：4星以上的「圣骑士」(0x107a)怪兽且可被特殊召唤
function c10613952.spfilter(c,e,tp)
	return c:IsSetCard(0x107a) and c:IsLevelAbove(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③取对象校验与发动前检查：确认chkc在自己墓地且满足spfilter，自己怪兽区有空位且墓地存在合法对象
function c10613952.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c10613952.spfilter(chkc,e,tp) end
	-- 检查自己主要怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1张满足spfilter条件的怪兽
		and Duel.IsExistingTarget(c10613952.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向tp发送选择提示消息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让tp从自己墓地选择1只满足spfilter条件的怪兽作为对象
	local g=Duel.SelectTarget(tp,c10613952.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息：将对象怪兽g特殊召唤(CATEGORY_SPECIAL_SUMMON)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果处理：若对象仍与效果关联则将其表侧表示特殊召唤
function c10613952.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽tc以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
