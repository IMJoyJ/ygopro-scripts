--鉄の檻
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：作为这张卡的发动时的效果处理，自己场上1只怪兽送去墓地。场地区域有「急流山的金宫」存在的场合，也能作为代替把对方场上的怪兽送去墓地。
-- ②：自己准备阶段，以这张卡的①的效果送去自己或者对方的墓地的1只怪兽为对象才能发动。这张卡破坏，那只怪兽在自己场上特殊召唤。
function c45072394.initial_effect(c)
	-- 登记卡片密码72283691（「急流山的金宫」），表明这张卡的效果文记载有该卡名
	aux.AddCodeList(c,72283691)
	-- 这个卡名的卡在1回合只能发动1张。①：作为这张卡的发动时的效果处理，自己场上1只怪兽送去墓地。场地区域有「急流山的金宫」存在的场合，也能作为代替把对方场上的怪兽送去墓地。【缺陷提示/YGO402】：e1效果处理会调用Duel.SendtoGrave送墓怪兽，但未设置e1:SetCategory(CATEGORY_TOGRAVE)，会影响依赖Effect.GetCategory检测送墓分类的连锁或AI判定，应补上SetCategory(CATEGORY_TOGRAVE)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,45072394+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c45072394.target)
	e1:SetOperation(c45072394.operation)
	c:RegisterEffect(e1)
	-- ②：自己准备阶段，以这张卡的①的效果送去自己或者对方的墓地的1只怪兽为对象才能发动。这张卡破坏，那只怪兽在自己场上特殊召唤。【缺陷提示/YGO402】：e2的SetCategory仅写了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_DESTROY（尽管sptg里已设置CATEGORY_DESTROY的OperationInfo且spop会破坏自身），应改为CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(45072394,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c45072394.spcon)
	e2:SetTarget(c45072394.sptg)
	e2:SetOperation(c45072394.spop)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
end
-- 发动时（①效果）的对象与可行性检查函数，判断是否存在可送去墓地的怪兽
function c45072394.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local loc=0
	-- 检查双方场地区域是否存在「急流山的金宫」（卡号72283691）；若存在则把可选区域扩展到对方怪兽区
	if Duel.IsEnvironment(72283691,PLAYER_ALL,LOCATION_FZONE) then
		loc=LOCATION_MZONE
	end
	-- 发动条件检查：确认自己怪兽区（或存在「急流山的金宫」时的双方怪兽区）至少有1只可被效果送去墓地的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGrave,tp,LOCATION_MZONE,loc,1,nil) end
end
-- ①效果的效果处理函数：选择怪兽送去墓地并打上标记、记录到效果对象供②效果追踪
function c45072394.operation(e,tp,eg,ep,ev,re,r,rp)
	local loc=0
	-- 处理时再次检查双方场地区域是否存在「急流山的金宫」，决定是否可以改为选对方场上的怪兽
	if Duel.IsEnvironment(72283691,PLAYER_ALL,LOCATION_FZONE) then
		loc=LOCATION_MZONE
	end
	-- 向自己玩家发送选择要送去墓地的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让自己从可选怪兽区中选择1只可以被送去墓地的怪兽
	local tc=Duel.SelectMatchingCard(tp,Card.IsAbleToGrave,tp,LOCATION_MZONE,loc,1,1,nil):GetFirst()
	-- 将该怪兽作为效果送去墓地，确认送墓成功且当前确实位于墓地后注册标识效果并保存对象。【缺陷提示/YGO402】：此处在e1的Operation中执行了Duel.SendtoGrave，但e1注册时未调用SetCategory(CATEGORY_TOGRAVE)，遗漏送墓分类声明，会影响依赖效果分类的判定与AI逻辑，应补充e1:SetCategory(CATEGORY_TOGRAVE)
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_GRAVE) then
		tc:RegisterFlagEffect(45072394,RESET_EVENT+RESETS_STANDARD,0,0)
		e:SetLabelObject(tc)
	end
end
-- ②效果的发动条件函数，限制只能在自己准备阶段发动
function c45072394.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否是效果控制者（自己）
	return Duel.GetTurnPlayer()==tp
end
-- ②效果的墓地怪兽筛选函数：必须是这张卡①效果送去墓地且仍保有本卡标识效果、并可被自己特殊召唤的怪兽
function c45072394.filter(c,e,tp)
	return c==e:GetLabelObject():GetLabelObject() and c:GetFlagEffect(45072394)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的取对象与操作信息设置函数：校验空位与墓地对象并设置破坏自身和特殊召唤的操作信息
function c45072394.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c45072394.filter(chkc,e,tp) end
	-- 检查自己主要怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己或对方墓地是否存在满足筛选条件且能成为效果对象的那1只怪兽
		and Duel.IsExistingTarget(c45072394.filter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp) end
	-- 向自己玩家发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己或对方墓地选择1只符合条件的怪兽作为本次连锁的对象
	local g=Duel.SelectTarget(tp,c45072394.filter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：预计破坏这张卡自身1张
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
	-- 设置当前连锁的操作信息：预计特殊召唤作为对象的那1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的效果处理函数：破坏这张卡自身，若破坏成功且对象仍与效果有关联，则将其在自己场上特殊召唤
function c45072394.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁取对象的那1只墓地怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认这张卡自身仍与效果关联并成功破坏这张卡，同时确认目标怪兽仍与效果关联。【缺陷提示/YGO402】：此处在e2的Operation中调用Duel.Destroy破坏自身，但e2注册时SetCategory只写了CATEGORY_SPECIAL_SUMMON，漏掉了CATEGORY_DESTROY（与sptg中的OperationInfo不一致），会影响读取效果Category属性的判定与AI逻辑，应改为CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON
	if c:IsRelateToEffect(e) and Duel.Destroy(c,REASON_EFFECT)~=0 and tc:IsRelateToEffect(e) then
		-- 将作为对象的怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
