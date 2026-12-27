--渦巻く海炎
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：可以从以下效果选择1个发动。
-- ●从手卡把1只水属性怪兽丢弃去墓地，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽破坏。
-- ●手卡1只炎属性怪兽破坏。那之后，自己可以抽1张。
-- ②：只有对方场上才有怪兽存在的场合，把墓地的这张卡除外，以自己墓地1只7·8星的水·炎属性怪兽为对象才能发动。那只怪兽特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册①二选一（丢水属性破坏对方表侧怪兽／破坏手卡炎属性并可抽1）发动效果与②除外墓地自身苏生自己墓地7·8星水·炎属性怪兽效果
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：可以从以下效果选择1个发动。●从手卡把1只水属性怪兽丢弃去墓地，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽破坏。●手卡1只炎属性怪兽破坏。那之后，自己可以抽1张。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：只有对方场上才有怪兽存在的场合，把墓地的这张卡除外，以自己墓地1只7·8星的水·炎属性怪兽为对象才能发动。那只怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	-- 设置②效果的发动代价：把墓地的这张卡除外
	e2:SetCost(aux.bfgcost)
	-- 【脚本缺陷/YGO301】注册②效果的目标函数s.sptg；s.sptg内部调用了Duel.IsExistingTarget和Duel.SelectTarget，但e2遗漏了e2:SetProperty(EFFECT_FLAG_CARD_TARGET)，导致②效果在ocgcore中不被识别为取对象效果（无视“不能成为效果对象”抗性、无法正确触发对象转移与对象检测），与卡文“以自己墓地1只7·8星的水·炎属性怪兽为对象才能发动”不符
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- ①效果的代价标记函数：将Label设为100以标识本次发动需支付手卡丢弃cost（被复制效果无cost发动时Label不为100）
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	if chk==0 then return true end
end
-- cost过滤函数：检查手卡是否为可以丢弃并作为代价送去墓地的水属性怪兽
function s.costfilter(c)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsDiscardable() and c:IsAbleToGraveAsCost()
end
-- 破坏过滤函数：检查手卡是否为炎属性怪兽
function s.desfilter(c)
	return c:IsAttribute(ATTRIBUTE_FIRE)
end
-- ①效果目标函数：检查两个分支各自是否满足发动条件，由玩家二选一后设置对应Category、Property（分支1设取对象并支付丢弃cost选定对象；分支2登记破坏手卡及抽卡分类）
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsFaceup() end
	local nocost=e:GetLabel()~=100
	-- 检查分支1是否可用：手卡存在除这张卡外可丢弃的水属性怪兽（或无需支付cost）且对方场上存在可成为对象的表侧表示怪兽
	local b1=(Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,c) or nocost) and Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil)
	-- 检查分支2是否可用：自己手卡存在至少1只炎属性怪兽
	local b2=Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_HAND,0,1,nil)
	if chk==0 then return b1 or b2 end
	-- 让玩家在可用的分支效果之间选择要发动的选项
	local op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,2)},  --"破坏对方场上表侧表示怪兽"
			{b2,aux.Stringid(id,3)})  --"手卡1只炎属性怪兽破坏"
	e:SetLabel(op)
	if op==1 then
		e:SetCategory(CATEGORY_DESTROY)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		if not nocost then
			-- 向自己玩家显示提示信息“请选择要送去墓地的卡”
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
			-- 让玩家从手卡选择1只水属性怪兽作为代价丢弃去墓地
			Duel.DiscardHand(tp,s.costfilter,1,1,REASON_DISCARD+REASON_COST)
		end
		-- 向自己玩家显示提示信息“请选择要破坏的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让玩家选择对方场上1只表侧表示怪兽作为效果对象
		local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
		-- 向系统登记破坏对方场上所选1只怪兽的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	else
		e:SetCategory(CATEGORY_DRAW+CATEGORY_DESTROY)
		-- 向系统登记破坏自己手卡1只怪兽的操作信息（处理时选择，不取对象）
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_HAND)
	end
end
-- ①效果处理函数：分支1将仍与效果相关的对象怪兽破坏；分支2破坏自己手卡1只炎属性怪兽，若成功且能抽卡则可任选抽1张
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==1 then
		-- 获取分支1在发动时指定的对方怪兽对象
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) then
			-- 将目标怪兽以效果破坏
			Duel.Destroy(tc,REASON_EFFECT)
		end
	else
		-- 向自己玩家显示提示信息“请选择要破坏的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让玩家从自己手卡选择1只炎属性怪兽
		local g=Duel.SelectMatchingCard(tp,s.desfilter,tp,LOCATION_HAND,0,1,1,nil)
		-- 以效果破坏所选的手卡炎属性怪兽，若成功破坏则继续检查自己是否能抽1张卡
		if Duel.Destroy(g,REASON_EFFECT)>0 and Duel.IsPlayerCanDraw(tp,1)
			-- 询问玩家是否要发动后续的抽1张卡效果
			and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then  --"是否抽卡？"
			-- 插入BreakEffect中断处理，使抽卡与前面的破坏手卡视为不同时处理
			Duel.BreakEffect()
			-- 自己以效果从卡组抽1张卡
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	end
end
-- ②效果发动条件函数：检查是否只有对方场上才有怪兽存在
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域的怪兽数量为0
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
		-- 检查对方怪兽区域的怪兽数量大于0
		and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
end
-- ②效果苏生过滤函数：检查卡片是否为7星或8星的水属性或炎属性且可以被特殊召唤的怪兽
function s.spfilter(c,e,tp)
	return c:IsAttribute(ATTRIBUTE_WATER+ATTRIBUTE_FIRE) and c:IsLevel(7,8) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果目标函数：检查自己怪兽区有空位且自己墓地有可成为对象的7·8星水·炎属性怪兽，并选择1只为对象
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【防御性瑕疵/YGO304】对象转移校验chkc缺少chkc:IsControler(tp)单侧控制者限定，与卡文“自己墓地”及Duel.IsExistingTarget单侧筛选不一致；当前OCG暂无能转移墓地对象的卡，属防御性修正建议
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp) end
	-- 发动可行性检查：确认自己怪兽区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己墓地存在至少1只符合条件的7·8星水·炎属性怪兽可成为对象
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己玩家显示提示信息“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只符合条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 向系统登记将所选墓地怪兽特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果处理函数：若对象怪兽仍与效果相关且不受王家长眠之谷影响，则将其表侧表示特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果在发动时指定的墓地怪兽对象
	local tc=Duel.GetFirstTarget()
	-- 检查对象怪兽是否仍与本效果关联且不受王家长眠之谷影响
	if tc:IsRelateToEffect(e) and aux.NecroValleyFilter()(tc) then
		-- 将目标怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
