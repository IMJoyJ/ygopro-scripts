--Audhumla, Progenitor of the Frozen Expanse
local s,id,o=GetID()
-- 初始化卡牌效果：注册从手卡特殊召唤的起动效果(e1)、送墓魔陷抽卡并追加特召水属性怪兽的起动效果(e2)以及对方连锁发动时盖放自身并保护里侧卡的诱发即时效果(e3)
function s.initial_effect(c)
	-- ①：场上有4张以上的卡存在的场合才能发动。这张卡从手卡特殊召唤。（这个卡名的①效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：把自己场上1张或2张魔法·陷阱卡送去墓地才能发动。自己抽出送去墓地的数量。那之后，可以从手卡把1只水属性怪兽特殊召唤。（这个卡名的②效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.drcost)
	e2:SetTarget(s.drtg)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
	-- ③：对方把卡的效果发动时才能发动。这张卡变成里侧守备表示，这个回合中自己场上的里侧表示的卡不会成为对方的效果的对象，不会被对方的效果破坏。（这个卡名的③效果1回合只能使用1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_MSET)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.poscon)
	e3:SetTarget(s.postg)
	e3:SetOperation(s.posop)
	c:RegisterEffect(e3)
end
-- 效果①的发动条件：检查双方场上合计是否存在4张以上的卡
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 统计并判断双方场上所有卡片的数量是否达到4张
	return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,4,nil)
end
-- 效果①的目标设定：检查己方怪兽区空位与自身特召条件，并设置特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动检查阶段确认己方怪兽区至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向引擎声明当前连锁将执行特殊召唤自身的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的处理函数：确认自身仍与连锁关联后将其从手卡表侧特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将手卡中的这张卡表侧表示特殊召唤到己方场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤可作为抽卡代价送去墓地的己方场上魔法·陷阱卡
function s.drfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGraveAsCost()
end
-- 效果②的代价函数：从己方场上将1张或2张魔法·陷阱卡送去墓地，并记录实际送墓数量
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动检查阶段确认己方场上存在至少1张可作为代价送墓的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.drfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	local ct=1
	-- 若己方可以抽2张卡则将最多可选送墓数量上限设为2
	if Duel.IsPlayerCanDraw(tp,2) then ct=2 end
	-- 发送选择提示，要求玩家选择要作为代价送去墓地的魔法·陷阱卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从己方场上选择1至ct张魔法·陷阱卡
	local g=Duel.SelectMatchingCard(tp,s.drfilter,tp,LOCATION_ONFIELD,0,1,ct,nil)
	-- 将选中的卡作为代价送去墓地，并把实际送墓张数保存到效果标签中
	e:SetLabel(Duel.SendtoGrave(g,REASON_COST))
end
-- 效果②的目标设定：检查己方能否抽卡，并设置目标玩家、抽卡数及抽卡操作信息
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动检查阶段确认己方至少可以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	local ct=e:GetLabel()
	-- 设置当前连锁的目标玩家为自己(tp)
	Duel.SetTargetPlayer(tp)
	-- 设置当前连锁的目标参数为实际送墓卡数量ct
	Duel.SetTargetParam(ct)
	-- 向引擎声明当前连锁将执行己方抽ct张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,ct)
end
-- 过滤手卡中可被该效果特殊召唤的水属性怪兽
function s.spfilter(c,e,tp)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的处理函数：先按送墓数量抽卡，成功抽卡后可选择从手卡特殊召唤1只水属性怪兽
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁中读取目标玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 执行抽卡操作并判断是否成功抽出至少1张卡
	if Duel.Draw(p,d,REASON_EFFECT)~=0 then
		-- 获取己方手卡中所有满足特召条件的水属性怪兽
		local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_HAND,0,nil,e,tp)
		-- 若手卡存在水属性怪兽、怪兽区有空位且玩家选择追加特召则继续执行
		if #g>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
			-- 插入效果中断，使之后的水属性怪兽特殊召唤与抽卡视为不同时处理
			Duel.BreakEffect()
			-- 发送选择提示，要求玩家选择要从手卡特殊召唤的水属性怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 将选中的水属性怪兽表侧表示特殊召唤到己方场上
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 效果③的发动条件：检查触发连锁的玩家是否为对方(1-tp)
function s.poscon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
-- 效果③的目标设定：确认自身可以盖放且本回合未适用过该保护标记，并设置表示形式变更操作信息
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 在发动检查阶段确认这张卡可变成里侧守备表示且己方本回合尚未注册过该效果标识
	if chk==0 then return c:IsCanTurnSet() and Duel.GetFlagEffect(tp,id)==0 end
	-- 向引擎声明当前连锁将改变这张卡的表示形式
	Duel.SetOperationInfo(0,CATEGORY_POSITION,c,1,0,0)
end
-- 效果③的处理函数：将自身变为里侧守备表示，并为己方场上所有里侧表示的卡赋予直到回合结束的抗对方取对象与抗对方效果破坏保护
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() and c:IsFaceup() then
		-- 将表侧表示的这张卡变更为里侧守备表示
		Duel.ChangePosition(c,POS_FACEDOWN_DEFENSE)
	end
	-- 直到回合结束时，自己场上的里侧表示的卡不会成为对方的效果的对象，不会被对方的效果破坏
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetTargetRange(LOCATION_ONFIELD,0)
	e1:SetTarget(s.efftg)
	-- 设置不会被效果破坏的判定函数为aux.indoval（仅防对方效果破坏）
	e1:SetValue(aux.indoval)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家tp注册全局的场上里侧卡防对方效果破坏的永续效果e1
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_SET_AVAILABLE)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	-- 设置不会成为效果对象的判定函数为aux.tgoval（仅防对方效果取对象）
	e2:SetValue(aux.tgoval)
	-- 为玩家tp注册全局的场上里侧卡防对方效果取对象的永续效果e2
	Duel.RegisterEffect(e2,tp)
	-- 为玩家tp注册直到回合结束的标识效果，记录本回合已适用过此保护效果
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
end
-- 保护范围过滤函数：仅对场上里侧表示的卡片生效
function s.efftg(e,c)
	return c:IsFacedown()
end
