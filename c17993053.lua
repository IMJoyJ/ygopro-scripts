--ケペルの金字塔
local s,id,o=GetID()
-- 注册这张卡的①场地魔法放置效果以及②墓地回收仪式怪兽效果
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：从卡组把1只不死族仪式怪兽送去墓地才能发动。从自己的卡组·墓地把1张场地魔法卡在自己的场地区域表侧表示放置。这张卡的发动后，直到回合结束时自己不能把不死族以外的怪兽的效果发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：对方场上有效果怪兽存在的场合，把墓地的这张卡除外，以自己墓地1只仪式怪兽为对象才能发动。那只怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.thcon)
	-- 设置②效果的代价为把墓地的这张卡除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- 过滤可作为代价送去墓地的不死族仪式怪兽
function s.tgfilter(c)
	return c:IsRace(RACE_ZOMBIE) and c:IsType(TYPE_RITUAL) and c:IsAbleToGraveAsCost()
end
-- ①效果的Cost函数：检查并从卡组把1只不死族仪式怪兽送去墓地
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在可送去墓地的不死族仪式怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向控制者发送“请选择要送去墓地的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从卡组选择1只满足条件的不死族仪式怪兽
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 将所选怪兽作为发动代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 过滤未被禁止使用且满足场上唯一性检查的场地魔法卡
function s.ffilter(c,tp)
	return c:IsType(TYPE_FIELD) and not c:IsForbidden() and c:CheckUniqueOnField(tp)
end
-- ①效果的Target函数：检查自己卡组·墓地是否存在可放置的场地魔法卡
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组或墓地是否存在至少1张可放置在场上的场地魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.ffilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,tp) end
end
-- ①效果的Operation函数：从卡组·墓地把1张场地魔法表侧放置到场地区，并施加本回合只能发动不死族怪兽效果的限制
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者发送“请选择要放置到场上的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 从自己卡组·墓地选择1张不受王家长眠之谷影响的可放置场地魔法卡
	local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.ffilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,tp):GetFirst()
	if tc then
		-- 获取自己场地区域当前已存在的场地魔法卡
		local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
		if fc then
			-- 若己方场地区已有卡，则按规则将其送去墓地
			Duel.SendtoGrave(fc,REASON_RULE)
			-- 中断当前效果处理以分隔原场地送墓与新场地放置的时点
			Duel.BreakEffect()
		end
		-- 将选择的场地魔法卡以表侧表示放置到自己的场地区域并立刻适用其效果
		Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
	end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 这张卡的发动后，直到回合结束时自己不能把不死族以外的怪兽的效果发动。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_CANNOT_ACTIVATE)
		e1:SetTargetRange(1,0)
		e1:SetValue(s.aclimit)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 为控制者注册直到回合结束时的怪兽效果发动限制
		Duel.RegisterEffect(e1,tp)
	end
end
-- 效果发动限制的判断函数：禁止发动不死族以外的怪兽的效果
function s.aclimit(e,re,tp)
	return re:IsActiveType(TYPE_MONSTER) and not re:GetHandler():IsRace(RACE_ZOMBIE)
end
-- 过滤表侧表示的效果怪兽
function s.efilter(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT)
end
-- ②效果的发动条件函数：判断对方场上是否存在表侧表示的效果怪兽
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查对方怪兽区是否存在至少1只表侧表示的效果怪兽
	return Duel.IsExistingMatchingCard(s.efilter,tp,0,LOCATION_MZONE,1,nil)
end
-- 过滤可加入手卡的仪式怪兽
function s.thfilter(c)
	return c:IsAllTypes(TYPE_RITUAL+TYPE_MONSTER) and c:IsAbleToHand()
end
-- ②效果的Target函数：验证对象合法性，并从自己墓地选取1只仪式怪兽作为对象
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.thfilter(chkc) end
	-- 检查自己墓地是否存在至少1只可作为对象的仪式怪兽
	if chk==0 then return Duel.IsExistingTarget(s.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向控制者发送“请选择要加入手牌的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1只仪式怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记将所选对象怪兽加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果的Operation函数：将仍与连锁相关且不受王家长眠之谷影响的对象怪兽加入手卡
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次效果选定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认对象存在、仍与当前连锁相关且不受王家长眠之谷效果限制
	if tc and tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) then
		-- 以效果将对象怪兽加入控制者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
