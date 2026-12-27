--DDD磐石王ダリウス
-- 效果：
-- 恶魔族3星怪兽×2
-- ①：1回合1次，把这张卡1个超量素材取除，以自己场上1张「契约书」卡为对象才能发动。那张卡破坏，自己从卡组抽1张。这个效果在对方回合也能发动。
-- ②：这张卡和对方怪兽进行战斗的伤害计算时，把这张卡1个超量素材取除才能发动。这张卡不会被那次战斗破坏，伤害计算后那只对方怪兽破坏，给与对方500伤害。
function c51497409.initial_effect(c)
	c:EnableReviveLimit()
	-- 恶魔族3星怪兽×2（为这张卡添加超量召唤手续）。
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_FIEND),3,2)
	-- ①：1回合1次，把这张卡1个超量素材取除，以自己场上1张「契约书」卡为对象才能发动。那张卡破坏，自己从卡组抽1张。这个效果在对方回合也能发动。【缺陷/YGO316/YGO402】效果e1完全漏写了e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW)，导致依赖SetCategory判定的效果与AI无法识别e1具备破坏和抽卡分类。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(51497409,0))  --"破坏并抽卡"
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c51497409.cost)
	e1:SetTarget(c51497409.ddtg)
	e1:SetOperation(c51497409.ddop)
	c:RegisterEffect(e1)
	-- ②：这张卡和对方怪兽进行战斗的伤害计算时，把这张卡1个超量素材取除才能发动。这张卡不会被那次战斗破坏，伤害计算后那只对方怪兽破坏，给与对方500伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(51497409,1))
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e2:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e2:SetCondition(c51497409.incon)
	e2:SetCost(c51497409.cost)
	e2:SetOperation(c51497409.inop)
	c:RegisterEffect(e2)
end
-- 效果代价函数cost：检查并从这张卡取除1个超量素材（作为发动代价REASON_COST）。
function c51497409.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 过滤函数：筛选自己场上表侧表示的「契约书」(0xae)卡。
function c51497409.ddfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xae)
end
-- 效果目标函数ddtg：校验对象转移chkc，并检查自己是否能够抽1张卡且自己场上存在可作为对象的表侧表示「契约书」卡。
function c51497409.ddtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and c51497409.ddfilter(chkc) end
	-- 发动可行性检查前半段：确认自己是否可以因效果抽1张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1)
		-- 发动可行性检查后半段：确认自己场上是否存在可成为对象的表侧表示「契约书」卡。
		and Duel.IsExistingTarget(c51497409.ddfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 向控制者发送选择提示信息「请选择要破坏的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从自己场上选择1张表侧表示的「契约书」卡作为对象并记录到g。
	local g=Duel.SelectTarget(tp,c51497409.ddfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 登记当前连锁的CATEGORY_DESTROY操作信息，目标为选中的「契约书」卡g，数量1。【缺陷关联/YGO402】对应效果e1的SetCategory漏写了CATEGORY_DESTROY。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 登记当前连锁的CATEGORY_DRAW操作信息，目标玩家为tp，抽卡数量1。【缺陷/YGO316】此处在顶层无条件声明了CATEGORY_DRAW，但效果e1完全省略了SetCategory，应为e1补上SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW)，否则依赖Effect.IsHasCategory的效果或AI判定会漏掉破坏和抽卡分类。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果处理函数ddop：获取对象卡tc，若其仍与效果有联系则破坏之，成功破坏后从卡组抽1张卡。【缺陷/YGO402】对应效果e1未设置CATEGORY_DESTROY。
function c51497409.ddop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象卡tc。
	local tc=Duel.GetFirstTarget()
	-- 若对象卡tc仍与本效果有联系，则以效果原因破坏之并检查实际破坏数量大于0。【缺陷/YGO402】发动型效果e1的Operation调用了Duel.Destroy，但e1完全未设置SetCategory（缺少CATEGORY_DESTROY），应补上e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW)。
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)>0 then
		-- 以效果原因(REASON_EFFECT)让控制者从卡组抽1张卡。
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
-- ②效果发动条件函数incon：检查与这张卡进行战斗的对象怪兽bc是否存在且属于对方控制。
function c51497409.incon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	return bc and bc:IsControler(1-tp)
end
-- ②效果处理函数inop：若自身仍与效果有联系，则在伤害阶段内给自身注册两个临时单一效果——不会被那次战斗破坏、以及伤害计算后触发破坏对方怪兽并造成500伤害。
function c51497409.inop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 这张卡不会被那次战斗破坏。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		c:RegisterEffect(e1)
		-- 伤害计算后那只对方怪兽破坏，给与对方500伤害。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_BATTLED)
		e2:SetOperation(c51497409.desop)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		c:RegisterEffect(e2)
	end
end
-- 延迟连续效果处理函数desop：获取与这张卡战斗的对象怪兽dc，若存在则以效果原因破坏之，成功破坏后给与对方500点效果伤害。
function c51497409.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local dc=c:GetBattleTarget()
	-- 若战斗对象怪兽dc存在，则以效果原因(REASON_EFFECT)破坏之并判断是否实际破坏。
	if dc and Duel.Destroy(dc,REASON_EFFECT)>0 then
		-- 以效果原因(REASON_EFFECT)给与对方玩家500点伤害。
		Duel.Damage(1-tp,500,REASON_EFFECT)
	end
end
