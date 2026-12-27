--炎王神 ガルドニクス・エタニティ
-- 效果：
-- 8星怪兽×2只以上
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：这张卡超量召唤的场合才能发动。场上的其他怪兽全部破坏。
-- ②：把这张卡1个超量素材取除，以场上1张魔法·陷阱卡为对象才能发动。那张卡破坏，这张卡的攻击力上升500。
-- ③：持有超量素材的这张卡被破坏的场合才能发动。把最多有这张卡持有的超量素材数量的「炎王」怪兽从自己墓地特殊召唤。
local s,id,o=GetID()
-- 初始化「炎王神 大鹏不死鸟·永炎」的苏生限制、超量召唤手续以及①②③三个效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加超量召唤手续：8星怪兽×2只以上
	aux.AddXyzProcedure(c,nil,8,2,nil,nil,99)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡超量召唤的场合才能发动。场上的其他怪兽全部破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(s.dmcon)
	e1:SetTarget(s.dmtg)
	e1:SetOperation(s.dmop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：把这张卡1个超量素材取除，以场上1张魔法·陷阱卡为对象才能发动。那张卡破坏，这张卡的攻击力上升500。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCost(s.dscost)
	e2:SetTarget(s.dstg)
	e2:SetOperation(s.dsop)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：持有超量素材的这张卡被破坏的场合才能发动。把最多有这张卡持有的超量素材数量的「炎王」怪兽从自己墓地特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCountLimit(1,id+o*2)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件：检查这张卡是否为超量召唤出场
function s.dmcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- ①效果的发动检查与操作信息设置：获取场上除自身外的全部怪兽，确认至少存在1只
function s.dmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取双方怪兽区除这张卡以外的全部怪兽组成的卡片组
	local g=Duel.GetMatchingGroup(nil,tp,LOCATION_MZONE,LOCATION_MZONE,e:GetHandler())
	if chk==0 then return #g>0 end
	-- 设置当前连锁操作信息：预计破坏场上除自身外的全部怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
-- ①效果的处理：获取场上除自身（若仍与效果关联则排除自身）外的全部怪兽并全部破坏
function s.dmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区除这张卡以外的全部怪兽（通过aux.ExceptThisCard(e)排除仍关联的自身）
	local g=Duel.GetMatchingGroup(nil,tp,LOCATION_MZONE,LOCATION_MZONE,aux.ExceptThisCard(e))
	-- 将场上其他怪兽全部以效果破坏
	Duel.Destroy(g,REASON_EFFECT)
end
-- ②效果的发动代价：检查并取除这张卡1个超量素材
function s.dscost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	c:RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②效果的发动对象检查与选择：选取场上1张魔法·陷阱卡作为对象并设置破坏操作信息
function s.dstg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsType(TYPE_SPELL+TYPE_TRAP) end
	-- 发动检查：确认场上是否存在至少1张可作为对象的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsType,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil,TYPE_SPELL+TYPE_TRAP) end
	-- 向操作玩家发送选择提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让操作玩家从双方场上选择1张魔法·陷阱卡作为效果对象
	local g=Duel.SelectTarget(tp,Card.IsType,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil,TYPE_SPELL+TYPE_TRAP)
	-- 设置当前连锁操作信息：预计破坏已选中的魔法·陷阱卡对象（数量1）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果的处理：破坏对象魔法·陷阱卡，若成功破坏且自身仍表侧在场并与效果关联，则自身攻击力上升500
function s.dsop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次效果指定的魔法·陷阱卡对象
	local tc=Duel.GetFirstTarget()
	-- 确认对象仍关联且成功以效果破坏，同时自身仍与效果关联并处于表侧表示
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)>0 and c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 这张卡的攻击力上升500。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		e1:SetValue(500)
		c:RegisterEffect(e1)
	end
end
-- ③效果的发动条件：确认被破坏前位于怪兽区
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_MZONE)
end
-- 墓地特殊召唤过滤函数：筛选可特殊召唤的「炎王」(0x81)怪兽
function s.filter(c,e,tp)
	return c:IsSetCard(0x81) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的发动检查：获取被破坏前持有的超量素材数量，确认大于0、自己怪兽区有空位且墓地有符合条件的「炎王」怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=e:GetHandler():GetPreviousOverlayCountOnField()
	-- 发动检查：确认被破坏前超量素材数大于0且自己怪兽区至少有1个空位
	if chk==0 then return ct>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检查：确认自己墓地存在至少1只符合filter条件的「炎王」怪兽
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	e:SetLabel(ct)
	-- 设置当前连锁操作信息：预计从自己墓地特殊召唤至少1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ③效果的处理：从自己墓地选择最多有此前记录的超量素材数量的「炎王」怪兽特殊召唤（存在未检查青眼精灵龙59822133及未按空位限制上限的缺陷）
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区没有可用空位则直接终止效果处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向操作玩家发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1至e:GetLabel()只「炎王」怪兽（缺陷：未先用Duel.GetLocationCount及青眼精灵龙59822133限制最大可选数量）
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_GRAVE,0,1,e:GetLabel(),nil,e,tp)
	if #g>0 then
		-- 将选中的「炎王」怪兽表侧表示特殊召唤到自己怪兽区。脚本缺陷(YGO383)：上限为e:GetLabel()可多于1只，但未检查青眼精灵龙(59822133)生效时将上限缩减为1（也未对ft取math.min），会导致青眼精灵龙在场时可选2只以上却无法同时特召
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
