--掃射特攻
-- 效果：
-- ①：1回合1次，把自己场上的机械族超量怪兽的超量素材任意数量取除，以那个数量的场上的卡为对象才能发动。那些卡破坏。
-- ②：这张卡在墓地存在的状态，自己场上的机械族超量怪兽被战斗或者对方的效果破坏的场合，从自己墓地把这张卡和1只机械族超量怪兽除外才能发动。给与对方除外的怪兽的阶级×200伤害。
function c51369889.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	c:RegisterEffect(e1)
	-- ①：1回合1次，把自己场上的机械族超量怪兽的超量素材任意数量取除，以那个数量的场上的卡为对象才能发动。那些卡破坏。（缺陷：e2缺少SetCategory(CATEGORY_DESTROY)；destg第47行IsExistingMatchingCard第6个参数误传tp而非nil,tp）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCost(c51369889.descost)
	e2:SetTarget(c51369889.destg)
	e2:SetOperation(c51369889.desop)
	c:RegisterEffect(e2)
	-- ②：这张卡在墓地存在的状态，自己场上的机械族超量怪兽被战斗或者对方的效果破坏的场合，从自己墓地把这张卡和1只机械族超量怪兽除外才能发动。给与对方除外的怪兽的阶级×200伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCondition(c51369889.damcon)
	e3:SetCost(c51369889.damcost)
	e3:SetTarget(c51369889.damtg)
	e3:SetOperation(c51369889.damop)
	c:RegisterEffect(e3)
end
-- ①效果的素材怪兽过滤函数：要求表侧机械族超量怪兽且玩家tp能从其取除至少1个超量素材作为代价。
function c51369889.rmfilter(c,tp)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE) and c:IsType(TYPE_XYZ) and c:CheckRemoveOverlayCard(tp,1,REASON_COST)
end
-- ①效果代价函数：仅将label置为100作标记，实际取除超量素材的操作延后至destg中执行。
function c51369889.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	return true
end
-- ①效果目标函数：检查可取除素材与可破坏对象，循环让玩家取除任意数量素材，再取同数量场上的卡为对象并登记破坏信息。（缺陷：第47行误将tp作为第6个ex参数传入，见ID 6）
function c51369889.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	if chk==0 then
		if e:GetLabel()==100 then
			e:SetLabel(0)
			-- 【真缺陷/LUA106】Duel.IsExistingMatchingCard第6个参数期望为排除卡ex(Card|Group|nil)，此处漏写nil直接把整数tp作为ex传入。经ocgcore(libduel.cpp:2690-2706)确认，整型会被忽略且extraargs=0，导致rmfilter(c,tp)收到tp=nil；随后libcard.cpp:1592的lua_tointeger(L,2)将nil转为0，使玩家1(tp==1)发动检测时以玩家0身份执行is_player_can_remove_overlay_card(field.cpp:3353)，造成EFFECT_OVERLAY_REMOVE_REPLACE代用判定错误。应改为Duel.IsExistingMatchingCard(c51369889.rmfilter,tp,LOCATION_MZONE,0,1,nil,tp)。
			return Duel.IsExistingMatchingCard(c51369889.rmfilter,tp,LOCATION_MZONE,0,1,tp)
				-- 检查场上是否存在至少1张可作为破坏对象的卡。
				and Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		else return false end
	end
	-- 统计场上当前可成为此效果对象的卡的数量作为可取除素材数上限。
	local rt=Duel.GetTargetCount(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	local ct=0
	local min=1
	while ct<rt do
		-- 提示玩家选择要取除超量素材的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DEATTACHFROM)  --"请选择要取除超量素材的怪兽"
		-- 让玩家从自己怪兽区选择1只满足rmfilter的机械族超量怪兽（第2次起可取消以停止取除）。
		local sg=Duel.SelectMatchingCard(tp,c51369889.rmfilter,tp,LOCATION_MZONE,0,min,1,nil,tp)
		if #sg==0 then break end
		sg:GetFirst():RemoveOverlayCard(tp,1,1,REASON_COST)
		ct=ct+1
		min=0
	end
	-- 提示玩家选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从双方场上选择与已取除素材数量ct相等的卡作为效果对象。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,ct,ct,nil)
	-- 登记破坏所选对象卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ①效果处理函数：筛选出仍与效果相关的对象卡并将其破坏。
function c51369889.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的对象卡组，并过滤出仍与本效果保持联系的卡。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 以效果原因破坏对象卡。【真缺陷/YGO402】e2在initial_effect中未调用e2:SetCategory(CATEGORY_DESTROY)（仅在destg第64行设置了SetOperationInfo，与e3设置了CATEGORY_DAMAGE不一致）。据ocgcore(libeffect.cpp:26/56/278)，e:GetCategory()/IsHasCategory不会包含CATEGORY_DESTROY，影响按分类判断的效果交互与AI识别；应为e2补充e2:SetCategory(CATEGORY_DESTROY)。
	Duel.Destroy(g,REASON_EFFECT)
end
-- ②效果触发过滤函数：检查被破坏的卡是否为自己场上曾表侧表示、因战斗或对方效果破坏的机械族超量怪兽。
function c51369889.cfilter(c,e,tp)
	return (c:IsReason(REASON_BATTLE) or (c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp))
		and c:IsPreviousPosition(POS_FACEUP) and c:IsType(TYPE_XYZ) and c:IsRace(RACE_MACHINE)
		and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp)
end
-- ②效果发动条件函数：确认事件组eg中存在满足cfilter的被破坏怪兽。
function c51369889.damcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c51369889.cfilter,1,nil,e,tp)
end
-- ②效果墓地除外过滤函数：要求机械族超量怪兽、可作为代价除外且阶级大于0。
function c51369889.damfilter(c)
	return c:IsType(TYPE_XYZ) and c:IsRace(RACE_MACHINE) and c:IsAbleToRemoveAsCost() and c:GetRank()>0
end
-- ②效果代价函数：检查自身及另1只满足damfilter的墓地机械族超量怪兽是否都可作为代价除外。
function c51369889.damcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost()
		-- 检查自己墓地是否存在除这张卡以外至少1只满足damfilter的机械族超量怪兽。
		and Duel.IsExistingMatchingCard(c51369889.damfilter,tp,LOCATION_GRAVE,0,1,c) end
	-- 提示玩家选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地选择1只满足damfilter的机械族超量怪兽。
	local g=Duel.SelectMatchingCard(tp,c51369889.damfilter,tp,LOCATION_GRAVE,0,1,1,c)
	e:SetLabel(g:GetFirst():GetRank())
	g:AddCard(c)
	-- 将所选怪兽与这张卡自身一并以表侧表示除外作为代价。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ②效果目标函数：指定伤害目标玩家为对方、伤害数值为所除外怪兽阶级×200并登记伤害信息。
function c51369889.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将效果目标玩家设定为对方(1-tp)。
	Duel.SetTargetPlayer(1-tp)
	-- 将效果目标参数设定为除外怪兽阶级×200。
	Duel.SetTargetParam(e:GetLabel()*200)
	-- 登记给与对方指定数值效果伤害的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,e:GetLabel()*200)
end
-- ②效果处理函数：读取目标玩家与伤害值并造成效果伤害。
function c51369889.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出预先设定的目标玩家与伤害参数。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因给与目标玩家d点伤害。
	Duel.Damage(p,d,REASON_EFFECT)
end
