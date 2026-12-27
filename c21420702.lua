--ブレイズ・キャノン－トライデント
-- 效果：
-- 这张卡把自己场上表侧表示存在的1张「烈焰加农炮」送去墓地才能发动。此外，自己的主要阶段时，选择对方场上1只怪兽才能发动。从手卡把1只炎族怪兽送去墓地，选择的对方怪兽破坏并给与对方基本分500分伤害。这个效果发动的回合，自己怪兽不能攻击。
function c21420702.initial_effect(c)
	-- 这张卡把自己场上表侧表示存在的1张「烈焰加农炮」送去墓地才能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c21420702.cost)
	c:RegisterEffect(e1)
	-- 此外，自己的主要阶段时，选择对方场上1只怪兽才能发动。从手卡把1只炎族怪兽送去墓地，选择的对方怪兽破坏并给与对方基本分500分伤害。这个效果发动的回合，自己怪兽不能攻击。（脚本缺陷[YGO402]：e2的SetCategory仅含CATEGORY_DESTROY+CATEGORY_DAMAGE，遗漏了必发的CATEGORY_TOGRAVE，尽管destg已登记该操作信息）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(21420702,0))  --"对方场上存在的1只怪兽破坏"
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCost(c21420702.descost)
	e2:SetTarget(c21420702.destg)
	e2:SetOperation(c21420702.desop)
	c:RegisterEffect(e2)
end
-- 定义发动代价过滤函数costfilter：判断是否为表侧表示、卡名为「烈焰加农炮」（69537999）且可作为cost送去墓地的卡
function c21420702.costfilter(c)
	return c:IsFaceup() and c:IsCode(69537999) and c:IsAbleToGraveAsCost()
end
-- 定义卡片发动cost函数：检查并选择自己魔陷区1张表侧表示的「烈焰加农炮」送去墓地作为cost
function c21420702.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性校验：确认自己魔陷区存在至少1张满足costfilter的「烈焰加农炮」
	if chk==0 then return Duel.IsExistingMatchingCard(c21420702.costfilter,tp,LOCATION_SZONE,0,1,nil) end
	-- 向己方发送选择提示：“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让己方从自己魔陷区选择1张满足costfilter的「烈焰加农炮」
	local g=Duel.SelectMatchingCard(tp,c21420702.costfilter,tp,LOCATION_SZONE,0,1,1,nil)
	-- 将选出的「烈焰加农炮」以cost原因送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 定义②效果的cost函数descost：要求本回合自己未曾进行攻击宣言，并施加本回合自己怪兽不能攻击的誓约限制
function c21420702.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性校验：检查自己本回合攻击宣言次数为0
	if chk==0 then return Duel.GetActivityCount(tp,ACTIVITY_ATTACK)==0 end
	-- 这个效果发动的回合，自己怪兽不能攻击。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_OATH)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 给己方玩家注册持续到回合结束阶段结束的不能攻击誓约效果e1
	Duel.RegisterEffect(e1,tp)
end
-- 定义处理时手卡送墓过滤函数disfilter：判断是否为炎族怪兽
function c21420702.disfilter(c)
	return c:IsRace(RACE_PYRO)
end
-- 定义②效果的target函数destg：校验对方怪兽区对象合法性并检查手卡存在炎族怪兽
function c21420702.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
	-- 发动可行性校验：检查自己手卡是否存在至少1只炎族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c21420702.disfilter,tp,LOCATION_HAND,0,1,nil)
		-- 检查对方怪兽区是否存在至少1只可成为效果对象的怪兽
		and Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
	-- 向己方发送选择提示：“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让己方选择对方怪兽区的1只怪兽作为效果对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计破坏对象怪兽g
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 设置操作信息：预计给予对方500点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
	-- 设置操作信息：预计将自己手卡的1只卡送去墓地（缺陷提示：e2:SetCategory却遗漏了CATEGORY_TOGRAVE）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)
end
-- 定义②效果的处理函数desop：从手卡选1只炎族怪兽送去墓地，成功后破坏对象怪兽并给予对方500伤害
function c21420702.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方发送选择提示：“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让己方从手卡选择1只炎族怪兽
	local g=Duel.SelectMatchingCard(tp,c21420702.disfilter,tp,LOCATION_HAND,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选出的炎族怪兽以效果原因送去墓地（脚本缺陷[YGO402]：e2的destg已调用SetOperationInfo登记CATEGORY_TOGRAVE且此处必然执行Duel.SendtoGrave，但e2:SetCategory仅写了CATEGORY_DESTROY+CATEGORY_DAMAGE而遗漏了CATEGORY_TOGRAVE，会导致依赖效果分类判断的交互与AI无法正确识别，应补齐CATEGORY_TOGRAVE）
		Duel.SendtoGrave(g,REASON_EFFECT)
		-- 获取本次连锁的对象怪兽tc
		local tc=Duel.GetFirstTarget()
		-- 若对象怪兽仍与效果e保持联系且将其成功破坏（返回值不为0）
		if tc and tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0 then
			-- 给予对方500点效果伤害
			Duel.Damage(1-tp,500,REASON_EFFECT)
		end
	end
end
