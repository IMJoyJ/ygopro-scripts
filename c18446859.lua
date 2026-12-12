--太陽神の処刑人－マキュラ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合或者从手卡·场上送去墓地的场合才能发动。从手卡·卡组把1张「太阳神」魔法·陷阱卡在自己场上盖放。把速攻魔法·陷阱卡盖放的场合，那张卡在盖放的回合也能发动。
-- ②：这个回合有「不死的太阳神」被送去自己墓地的场合，结束阶段才能发动。墓地的这张卡加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：关联「不死的太阳神」卡名，注册召唤·特殊召唤·从手卡/场上送墓时触发的①效果（盖放「太阳神」魔陷并允许当回合发动速攻/陷阱）、结束阶段触发的②效果（自身从墓地回手），以及监听「不死的太阳神」入墓的全局持续检查效果。
function s.initial_effect(c)
	-- 在卡片元数据中记载关联卡「不死的太阳神」（58406693）的卡名。
	aux.AddCodeList(c,58406693)
	-- 这个卡名的①②的效果1回合各能使用1次。 ①：这张卡召唤·特殊召唤的场合或者从手卡·场上送去墓地的场合才能发动。从手卡·卡组把1张「太阳神」魔法·陷阱卡在自己场上盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"盖放效果"
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.settg)
	e1:SetOperation(s.setop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(s.setcon)
	c:RegisterEffect(e3)
	-- 这个卡名的①②的效果1回合各能使用1次。 ②：这个回合有「不死的太阳神」被送去自己墓地的场合，结束阶段才能发动。墓地的这张卡加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"回到手卡"
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1,id+o)
	e4:SetCondition(s.thcon)
	e4:SetTarget(s.thtg)
	e4:SetOperation(s.thop)
	c:RegisterEffect(e4)
	if not s.global_check then
		s.global_check=true
		-- ②：这个回合有「不死的太阳神」被送去自己墓地的场合，
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_TO_GRAVE)
		ge1:SetOperation(s.checkop)
		-- 在决斗中全局注册持续触发效果 ge1，用于实时监听卡片送去墓地的事件。
		Duel.RegisterEffect(ge1,0)
	end
end
-- 全局监测过滤函数：判断被送去墓地的卡片是否为控制者为 tp 的「不死的太阳神」（58406693）。
function s.checkfilter(c,tp)
	return c:IsCode(58406693) and c:IsControler(tp)
end
-- 全局监测处理函数：在有卡片送去墓地时遍历双方玩家，若该玩家有「不死的太阳神」被送去墓地则为其注册持续至本回合结束的标识效果。
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	for p=0,1 do
		-- 若送去墓地的卡组中存在控制者为 p 的「不死的太阳神」，则为玩家 p 注册持续到本回合结束阶段重置的标识效果。
		if eg:IsExists(s.checkfilter,1,nil,p) then Duel.RegisterFlagEffect(p,id,RESET_PHASE+PHASE_END,0,1) end
	end
end
-- ①效果在送墓时点的发动条件判断函数：确认这张卡是从手卡或场上被送去墓地的。
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_HAND+LOCATION_ONFIELD)
end
-- ①效果的盖放过滤函数：筛选卡名含有「太阳神」且当前可以盖放的魔法·陷阱卡。
function s.setfilter(c)
	return c:IsSetCard(0x1ef) and c:IsSSetable()
end
-- ①效果的目标检查函数：在检查阶段确认手卡或卡组中存在至少1张可盖放的「太阳神」魔法·陷阱卡。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在检查阶段（chk==0），确认自己卡组或手卡存在至少1张可盖放的「太阳神」魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil) end
end
-- ①效果的处理函数：从手卡或卡组选择1张「太阳神」魔法·陷阱卡盖放到自己场上；若盖放的是速攻魔法或陷阱卡，则赋予其盖放的回合也能发动的永续效果。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向发动玩家发送选择要盖放的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让发动玩家从卡组或手卡选择1张可盖放的「太阳神」魔法·陷阱卡。
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil)
	local tc=g:GetFirst()
	-- 检查是否成功选中卡片并将其盖放到自己场上。
	if g:GetCount()>0 and Duel.SSet(tp,tc)>0 then
		if tc:IsType(TYPE_TRAP+TYPE_QUICKPLAY) then
			-- 把速攻魔法·陷阱卡盖放的场合，那张卡在盖放的回合也能发动。
			local e1=Effect.CreateEffect(c)
			e1:SetDescription(aux.Stringid(id,2))  --"适用「太阳神的处刑人-摩休罗」的效果来发动"
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
			if tc:IsType(TYPE_QUICKPLAY) then
				e1:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
			else
				e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
			end
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
-- ②效果的发动条件判断函数：检查发动玩家本回合是否拥有「不死的太阳神」曾被送去墓地的全局标识效果。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查玩家 tp 本回合记录「不死的太阳神」送去墓地的标识效果数量是否不为0。
	return Duel.GetFlagEffect(tp,id)~=0
end
-- ②效果的目标设置函数：在检查阶段确认墓地的这张卡可以加入手卡，并登记将自身加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 登记将墓地中的这张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ②效果的处理函数：确认这张卡仍与当前连锁关联且不受王家长眠之谷限制时，将其加入玩家手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡是否仍与当前连锁关联，并且不受「王家长眠之谷」等墓地干涉效果的阻止。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将墓地中的这张卡以效果原因（REASON_EFFECT）加入玩家手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
