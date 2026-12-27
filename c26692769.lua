--幻影騎士団ラスティ・バルディッシュ
-- 效果：
-- 暗属性怪兽2只以上
-- 这张卡不能作为连接素材。这个卡名的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。从卡组把1只「幻影骑士团」怪兽送去墓地。那之后，从卡组把1张「幻影」魔法·陷阱卡在自己的魔法与陷阱区域盖放。
-- ②：这张卡在怪兽区域存在的状态，这张卡所连接区有暗属性超量怪兽特殊召唤的场合，以场上1张卡为对象才能发动。那张卡破坏。
function c26692769.initial_effect(c)
	-- 定义连接召唤手续：使用暗属性怪兽2只以上作为连接素材（结合下方c:EnableReviveLimit()完成连接怪兽的苏生限制）
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkAttribute,ATTRIBUTE_DARK),2)
	c:EnableReviveLimit()
	-- ①：自己主要阶段才能发动。从卡组把1只「幻影骑士团」怪兽送去墓地。那之后，从卡组把1张「幻影」魔法·陷阱卡在自己的魔法与陷阱区域盖放。（注：与②共受「这个卡名的①②的效果1回合各能使用1次」限制）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,26692769)
	e1:SetTarget(c26692769.target)
	e1:SetOperation(c26692769.operation)
	c:RegisterEffect(e1)
	-- ②：这张卡在怪兽区域存在的状态，这张卡所连接区有暗属性超量怪兽特殊召唤的场合，以场上1张卡为对象才能发动。那张卡破坏。（注：本效果与①共受「这个卡名的①②的效果1回合各能使用1次」限制；且descon仅用GetLinkedGroup()判断，存在YGO396漏触发缺陷，见descon注释）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetDescription(aux.Stringid(26692769,0))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,26692770)
	e2:SetCondition(c26692769.descon)
	e2:SetTarget(c26692769.destg)
	e2:SetOperation(c26692769.desop)
	c:RegisterEffect(e2)
	-- 这张卡不能作为连接素材。（永续效果外文本，不会被无效、不能被复制）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
-- 定义过滤函数tgfilter：筛选卡名字段为「幻影骑士团」(0x10db)、能够送去墓地且为怪兽的卡
function c26692769.tgfilter(c)
	return c:IsSetCard(0x10db) and c:IsAbleToGrave() and c:IsType(TYPE_MONSTER)
end
-- 定义过滤函数setfilter：筛选卡名字段为「幻影」(0xdb)、为魔法或陷阱卡且可以盖放的卡
function c26692769.setfilter(c)
	return c:IsSetCard(0xdb) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
-- 效果①的target回调：检查发动条件，确认卡组同时存在符合条件的「幻影骑士团」怪兽与「幻影」魔法·陷阱卡
function c26692769.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前校验卡组是否存在至少1只满足tgfilter的「幻影骑士团」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c26692769.tgfilter,tp,LOCATION_DECK,0,1,nil)
		-- 同时校验卡组是否存在至少1张满足setfilter的「幻影」魔法·陷阱卡
		and Duel.IsExistingMatchingCard(c26692769.setfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 声明当前连锁将执行从自己卡组把1张卡送去墓地的操作信息（供星尘龙、王谷等效果检测）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- 效果①的operation回调：先从卡组选1只「幻影骑士团」怪兽送去墓地，确认实际进入墓地后，中断时点并从卡组选1张「幻影」魔法·陷阱卡在自己场上盖放
function c26692769.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示信息「请选择要送去墓地的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己卡组选择1只满足tgfilter的「幻影骑士团」怪兽
	local g=Duel.SelectMatchingCard(tp,c26692769.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 确认选到了卡、成功以效果送去墓地且该卡当前确实位于墓地
	if #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 and g:GetFirst():IsLocation(LOCATION_GRAVE) then
		-- 向自己发送选择提示信息「请选择要盖放的卡」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
		-- 让玩家从自己卡组选择1张满足setfilter的「幻影」魔法·陷阱卡并取出该卡对象
		local tc=Duel.SelectMatchingCard(tp,c26692769.setfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
		if tc then
			-- 中断当前效果处理，使盖放与送去墓地视为不同时处理（符合「那之后」的文本，可能造成错时点）
			Duel.BreakEffect()
			-- 将选出的「幻影」魔法·陷阱卡盖放到自己的魔法与陷阱区域
			Duel.SSet(tp,tc)
		end
	end
end
-- 定义过滤函数descfilter：检查怪兽是否表侧表示、为超量怪兽、暗属性且位于连接组lg中（注：若特召后立刻离场，IsFaceup()与lg:IsContains(c)均会返回false，配合descon的YGO396缺陷导致漏触发）
function c26692769.descfilter(c,lg)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsAttribute(ATTRIBUTE_DARK) and lg:IsContains(c)
end
-- 效果②的发动条件函数descon：检查本次特殊召唤事件组eg中是否存在位于这张卡所连接区的暗属性超量怪兽（注：仅用GetLinkedGroup()检查，未处理召唤后立刻离场的怪兽，存在YGO396漏触发缺陷）
function c26692769.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷/YGO396】此处仅通过GetLinkedGroup()获取当前仍留在连接区的怪兽组，未配合GetLinkedZone()与GetPreviousSequence()记录/判定离场前的连接区域；若暗属性超量怪兽特殊召唤至所连接区后在连锁/诱发判定前立刻离场（如自爆或被立即除去），GetLinkedGroup()不再包含该卡（且descfilter的IsFaceup()也为false），会导致②效果漏触发（参见#1051）。正确思路是同时使用GetLinkedZone()结合离场前位置（GetPreviousLocation/GetPreviousControler/GetPreviousSequence）判定
	local lg=e:GetHandler():GetLinkedGroup()
	return eg:IsExists(c26692769.descfilter,1,nil,lg)
end
-- 效果②的target回调：校验并选取场上1张卡作为破坏对象，同时设置破坏操作信息
function c26692769.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	-- 发动前校验双方场上是否存在至少1张可成为对象的卡
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向自己发送选择提示信息「请选择要破坏的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家在双方场上选择1张卡作为本效果的对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 声明当前连锁将破坏已选中的对象卡g（1张，双方场上范围）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,PLAYER_ALL,LOCATION_ONFIELD)
end
-- 效果②的operation回调：取得对象卡，若其仍与本效果存在关联则将其以效果破坏
function c26692769.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果发动时指定的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因破坏该对象卡
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
