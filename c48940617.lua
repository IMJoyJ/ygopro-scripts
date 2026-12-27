--光器の降雷
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上有通常怪兽或「塞尼特」仪式怪兽存在，对方把魔法·陷阱卡发动时才能发动。那个发动无效并破坏。
-- ②：自己场上的通常怪兽卡的攻击力合计比3000高的场合，把墓地的这张卡除外才能发动。从自己的卡组·墓地把「光器之降雷」以外的1张「塞尼特」魔法·陷阱卡在自己场上盖放。
local s,id,o=GetID()
-- 初始化卡片效果，注册①的无效并破坏对方魔陷发动的e1，以及②的墓地除外自身从卡组·墓地盖放「塞尼特」魔陷的诱发即时效果e2
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己场上有通常怪兽或「塞尼特」仪式怪兽存在，对方把魔法·陷阱卡发动时才能发动。那个发动无效并破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动无效并破坏"
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：自己场上的通常怪兽卡的攻击力合计比3000高的场合，把墓地的这张卡除外才能发动。从自己的卡组·墓地把「光器之降雷」以外的1张「塞尼特」魔法·陷阱卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"盖放"
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCondition(s.setcon)
	-- 使用aux.bfgcost作为②效果的发动代价，将墓地的这张卡表侧除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
-- 定义①效果的在场条件过滤函数：检查是否为表侧表示的通常怪兽，或「塞尼特」仪式怪兽
function s.cfilter(c)
	return c:IsFaceup() and (c:IsType(TYPE_NORMAL) or c:IsSetCard(0x1eb) and c:IsType(TYPE_RITUAL))
end
-- ①效果的发动条件函数：确认自己怪兽区存在满足s.cfilter的怪兽，且对方发动了可被无效的魔法·陷阱卡
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己（tp）怪兽区是否存在至少1只满足s.cfilter的表侧表示怪兽
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 【误报 / 风格建议 YGO104】检查连锁发动者不是自己、该连锁为魔法·陷阱卡的发动（EFFECT_TYPE_ACTIVATE）且可被无效。经核实ocgcore processor.cpp:4286，EVENT_CHAINING传入的rp恒为clit.triggering_player（0或1），不会为PLAYER_NONE，因此此处rp~=tp在实际对局中不会误判；改写为rp==1-tp属于更稳健的防御性写法
		and rp~=tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and Duel.IsChainNegatable(ev)
end
-- ①效果的发动目标与操作信息函数：登记无效发动以及（若与效果关联）破坏信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记效果处理信息：预计无效连锁效果eg（1张）的发动
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	-- 若连锁发动卡仍与自身效果关联，登记预计破坏eg（1张）的操作信息
	if re:GetHandler():IsRelateToEffect(re) then Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0) end
end
-- ①效果的处理函数：使连锁ev的发动无效，若成功且对应卡仍与该连锁关联则将其破坏
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁ev的发动无效，并在无效成功且发动卡仍与连锁ev关联时进入破坏分支
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToChain(ev) then
		-- 将发动被无效的魔法·陷阱卡eg以效果原因破坏
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- 定义②效果的统计过滤函数：检查自己场上（含怪兽区与魔陷区）表侧表示的卡是否同时具备通常与怪兽种类（即「通常怪兽卡」）
function s.csfilter(c)
	return c:IsFaceup() and c:IsAllCardTypes(TYPE_NORMAL+TYPE_MONSTER)
end
-- 定义攻击力取值函数：在怪兽区时取当前攻击力，非怪兽状态（如置于魔陷区的通常怪兽卡）时取原本攻击力
function s.getatk(c)
	if c:IsType(TYPE_MONSTER) then
		return c:GetAttack()
	else
		return c:GetBaseAttack()
	end
end
-- ②效果的发动条件函数：统计自己场上全部表侧表示通常怪兽卡的攻击力合计是否严格大于3000
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己（tp）场上（LOCATION_ONFIELD）所有满足s.csfilter的表侧表示通常怪兽卡
	local g=Duel.GetMatchingGroup(s.csfilter,tp,LOCATION_ONFIELD,0,nil)
	return g:GetSum(s.getatk)>3000
end
-- 定义②效果的盖放候选过滤函数：卡名不为本卡、属于「塞尼特」字段、为魔法或陷阱卡且可以盖放
function s.setfilter(c)
	return not c:IsCode(id) and c:IsSetCard(0x1eb) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
-- ②效果的发动合法性检查函数：确认自己卡组·墓地是否存在至少1张满足s.setfilter的可盖放卡
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己（tp）卡组·墓地是否存在至少1张满足s.setfilter的「塞尼特」魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
end
-- ②效果的处理函数：从自己卡组·墓地选择1张满足条件（且受王家长眠之谷限制）的「塞尼特」魔法·陷阱卡盖放到自己场上
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送提示消息，提示选择要盖放的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家tp从自己卡组·墓地选择1张满足s.setfilter且通过NecroValleyFilter校验的卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		-- 将所选「塞尼特」魔法·陷阱卡盖放到自己（tp）场上
		Duel.SSet(tp,g)
	end
end
