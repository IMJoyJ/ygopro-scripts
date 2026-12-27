--聖騎士王アルトリウス
-- 效果：
-- 4星「圣骑士」怪兽×2
-- ①：这张卡超量召唤成功时，以自己墓地最多3张「圣剑」装备魔法卡为对象才能发动（同名卡最多1张）。那些卡给这张卡装备。
-- ②：1回合1次，把这张卡1个超量素材取除才能发动。选最多有自己场上的「圣剑」装备魔法卡数量的场上的魔法·陷阱卡破坏。
function c21223277.initial_effect(c)
	-- 注册超量召唤手续：以2只4星「圣骑士」怪兽为超量素材
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x107a),4,2)
	c:EnableReviveLimit()
	-- ①：这张卡超量召唤成功时，以自己墓地最多3张「圣剑」装备魔法卡为对象才能发动（同名卡最多1张）。那些卡给这张卡装备。（脚本缺陷[YGO382]：filter与operation未校验not c:IsForbidden()，禁止令生效时墓地被禁止的「圣剑」仍可被取对象并装备）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(21223277,0))  --"装备"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c21223277.condition)
	e1:SetTarget(c21223277.target)
	e1:SetOperation(c21223277.operation)
	c:RegisterEffect(e1)
	-- ②：1回合1次，把这张卡1个超量素材取除才能发动。选最多有自己场上的「圣剑」装备魔法卡数量的场上的魔法·陷阱卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(21223277,1))  --"魔陷破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCost(c21223277.descost)
	e2:SetTarget(c21223277.destg)
	e2:SetOperation(c21223277.desop)
	c:RegisterEffect(e2)
end
-- 定义①效果的发动条件函数：检查这张卡是否通过超量召唤方式特殊召唤
function c21223277.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- 定义①效果的对象过滤函数filter：判断是否为「圣剑」卡、能否成为效果对象、是否满足场上同名唯一性且能装备给ec（脚本缺陷[YGO382]：缺少not c:IsForbidden()校验，无法拦截被禁止令宣言的「圣剑」卡）
function c21223277.filter(c,e,tp,ec)
	return c:IsSetCard(0x207a) and c:IsCanBeEffectTarget(e) and c:CheckUniqueOnField(tp) and c:CheckEquipTarget(ec)
end
-- 定义①效果的target函数：检查魔陷区空位与可选目标，从自己墓地选择1至min(空位数,3)张卡名各不相同的「圣剑」卡作为对象并登记离墓操作信息
function c21223277.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c21223277.filter(chkc,e,tp,e:GetHandler()) end
	if chk==0 then
		-- 发动可行性校验：确认自己魔陷区至少有1个可用空位
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return false end
		-- 检查自己墓地是否存在至少1张满足filter条件的「圣剑」卡
		return Duel.IsExistingMatchingCard(c21223277.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp,e:GetHandler())
	end
	-- 获取自己魔陷区当前可用的空位数量ft
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	-- 获取自己墓地所有满足filter条件的「圣剑」卡组成卡片组g
	local g=Duel.GetMatchingGroup(c21223277.filter,tp,LOCATION_GRAVE,0,nil,e,tp,e:GetHandler())
	-- 向己方发送选择提示：“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让己方从g中选择1至min(ft,3)张卡名互不相同的卡作为装备对象组g1
	local g1=g:SelectSubGroup(tp,aux.dncheck,false,1,math.min(ft,3))
	-- 将选出的卡片组g1设为当前连锁的对象
	Duel.SetTargetCard(g1)
	-- 登记操作信息：本次连锁涉及将g1从墓地移出（CATEGORY_LEAVE_GRAVE）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g1,g1:GetCount(),0,0)
end
-- 定义①效果的处理函数operation：确认魔陷区空位与自身表侧在场状态后，逐张将与效果保持联系的对象卡装备给自身并触发EquipComplete（脚本缺陷[YGO382]：循环内调用Duel.Equip前未检查not tc:IsForbidden()）
function c21223277.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取处理时自己魔陷区当前可用的空位数量ft
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	-- 获取当前连锁的对象卡片组并过滤出仍与效果e保持联系的卡
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if ft<g:GetCount() then return end
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	local tc=g:GetFirst()
	while tc do
		-- 将对象卡tc作为己方的装备卡表侧装备给c，is_step=true以便最后统一调用EquipComplete（脚本缺陷[YGO382]：真实缺陷，缺少not c:IsForbidden()校验；ocgcore的field::equip与card_check_equip_target均不检查STATUS_FORBIDDEN，导致禁止令生效时墓地被禁止的「圣剑」仍可被装备，违背禁止令裁定fid=14185/14310）
		Duel.Equip(tp,tc,c,true,true)
		tc=g:GetNext()
	end
	-- 在所有分步装备完成后统一触发装备相关时点与事件
	Duel.EquipComplete()
end
-- 定义②效果的发动代价函数descost：检查并取除这张卡的1个超量素材作为cost
function c21223277.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 定义计数过滤函数cfilter：判断是否为自己场上表侧表示的「圣剑」装备魔法卡
function c21223277.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x207a) and c:IsType(TYPE_EQUIP) and c:IsType(TYPE_SPELL)
end
-- 定义破坏过滤函数desfilter：判断是否为魔法卡或陷阱卡
function c21223277.desfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 定义②效果的target函数destg：检查自己场上是否存在「圣剑」装备魔法卡且场上存在可破坏的魔法·陷阱卡，并登记破坏操作信息
function c21223277.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔陷区是否存在至少1张满足cfilter的表侧「圣剑」装备魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c21223277.cfilter,tp,LOCATION_SZONE,0,1,nil)
		-- 检查双方场上是否存在至少1张满足desfilter的魔法·陷阱卡
		and Duel.IsExistingMatchingCard(c21223277.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 获取双方场上所有魔法·陷阱卡组成卡片组g
	local g=Duel.GetMatchingGroup(c21223277.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 设置操作信息：预计破坏g中的至少1张卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 定义②效果的处理函数desop：统计自己场上「圣剑」装备魔法卡数量ct，选最多ct张场上的魔法·陷阱卡破坏
function c21223277.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 统计处理时自己魔陷区表侧表示的「圣剑」装备魔法卡数量ct
	local ct=Duel.GetMatchingGroupCount(c21223277.cfilter,tp,LOCATION_SZONE,0,nil)
	if ct==0 then return end
	-- 向己方发送选择提示：“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让己方从双方场上选择1至ct张魔法·陷阱卡
	local g=Duel.SelectMatchingCard(tp,c21223277.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,nil)
	if g:GetCount()>0 then
		-- 将选出的魔法·陷阱卡以效果原因破坏
		Duel.Destroy(g,REASON_EFFECT)
	end
end
