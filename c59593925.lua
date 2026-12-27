--共鳴破
-- 效果：
-- 只要这张卡在场上存在，每次名字带有「共鸣者」的怪兽作为同调素材送去墓地，选择对方场上存在的1张卡破坏。这张卡在发动后第2次的自己的结束阶段时破坏。
function c59593925.initial_effect(c)
	-- 这张卡的发动效果：在自由时点发动这张永续陷阱，并将自身的回合计数器初始化为0。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c59593925.target)
	c:RegisterEffect(e1)
	-- 只要这张卡在场上存在，每次名字带有「共鸣者」的怪兽作为同调素材送去墓地，选择对方场上存在的1张卡破坏。【真实脚本缺陷/YGO402】e2的destg已设置CATEGORY_DESTROY操作信息且desop执行破坏，但遗漏了e2:SetCategory(CATEGORY_DESTROY)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(59593925,0))  --"破坏"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_BE_MATERIAL)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c59593925.descon)
	e2:SetTarget(c59593925.destg)
	e2:SetOperation(c59593925.desop)
	c:RegisterEffect(e2)
	-- 这张卡在发动后第2次的自己的结束阶段时破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c59593925.sdescon)
	e3:SetOperation(c59593925.sdesop)
	c:RegisterEffect(e3)
end
-- e1的Target函数：无额外发动条件，发动时将自身的回合计数器重置为0
function c59593925.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	e:GetHandler():SetTurnCounter(0)
end
-- e2的素材过滤函数：筛选当前位于墓地且卡名带有「共鸣者」（0x57）的怪兽
function c59593925.cfilter(c)
	return c:IsLocation(LOCATION_GRAVE) and c:IsSetCard(0x57)
end
-- e2的发动条件函数：判定原因为同调素材（REASON_SYNCHRO）且本次素材组eg中存在「共鸣者」怪兽进入墓地
function c59593925.descon(e,tp,eg,ep,ev,re,r,rp)
	return r==REASON_SYNCHRO and eg:IsExists(c59593925.cfilter,1,nil)
end
-- e2的Target函数：必发取对象效果，选择对方场上1张卡并设置破坏操作信息
function c59593925.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() end
	if chk==0 then return true end
	-- 发送选择要破坏的卡的客户端提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 取对象选择对方场上1张卡
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息为破坏所选目标卡（CATEGORY_DESTROY）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- e2的Operation函数：获取目标卡，若其仍与本效果有联系则以效果破坏
function c59593925.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对方场上的目标卡
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 【真实脚本缺陷/YGO402】以效果破坏目标卡。虽然destg已调用Duel.SetOperationInfo(0,CATEGORY_DESTROY,...)，但效果e2注册时漏写了e2:SetCategory(CATEGORY_DESTROY)，会导致依赖re:IsHasCategory(CATEGORY_DESTROY)的效果判定与AI识别失败；应为e2补上SetCategory(CATEGORY_DESTROY)
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- e3自毁效果的条件函数：只在自己的结束阶段触发
function c59593925.sdescon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家是否为这张卡的控制者
	return Duel.GetTurnPlayer()==tp
end
-- e3自毁效果的处理函数：每次自己的结束阶段将回合计数器加1，计数达到2时以规则破坏自身
function c59593925.sdesop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=c:GetTurnCounter()
	ct=ct+1
	c:SetTurnCounter(ct)
	if ct==2 then
		-- 计数达到2时以REASON_RULE破坏这张卡自身（无视代破和不能破坏效果）
		Duel.Destroy(c,REASON_RULE)
	end
end
