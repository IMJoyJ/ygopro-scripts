--おジャマ・ピンク
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：这张卡从手卡·场上送去墓地的场合才能发动。双方玩家从卡组抽1张，那之后选1张手卡丢弃。这个效果让自己把「扰乱」卡丢弃的场合，可以再指定没有使用的对方的怪兽区域1处。那个区域直到对方回合结束时不能使用。
function c42517468.initial_effect(c)
	-- 这个卡名的效果1回合只能使用1次。①：这张卡从手卡·场上送去墓地的场合才能发动。双方玩家从卡组抽1张，那之后选1张手卡丢弃。这个效果让自己把「扰乱」卡丢弃的场合，可以再指定没有使用的对方的怪兽区域1处。那个区域直到对方回合结束时不能使用。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(42517468,1))
	e1:SetCategory(CATEGORY_HANDES_SELF+CATEGORY_HANDES_OPPO+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCountLimit(1,42517468)
	e1:SetCondition(c42517468.thcon)
	e1:SetTarget(c42517468.target)
	e1:SetOperation(c42517468.activate)
	c:RegisterEffect(e1)
end
-- ①效果的发动条件：确认这张卡送去墓地前位于手卡或场上。
function c42517468.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_HAND+LOCATION_ONFIELD)
end
-- ①效果的发动前提检查与操作信息设置：确认双方都可抽1张卡并登记抽卡及丢弃信息。
function c42517468.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提检查：确认双方玩家均能够通过效果抽1张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) and Duel.IsPlayerCanDraw(1-tp,1) end
	-- 设置连锁操作信息：预计自己丢弃1张手卡。
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
	-- 设置连锁操作信息：预计对方丢弃1张手卡。
	Duel.SetOperationInfo(0,CATEGORY_HANDES_OPPO,nil,0,1-tp,1)
	-- 设置连锁操作信息：预计双方玩家各抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,PLAYER_ALL,1)
end
-- ①效果处理：双方各抽1张卡，中断后依次洗切手卡并选1张丢弃；若自己丢弃了「扰乱」卡且对方有未使用怪兽区，可再封锁1处至对方回合结束。【真实缺陷 / YGO117】第42行2参Duel.GetLocationCount漏传PLAYER_NONE, 0，会受出场/召唤限制干扰。
function c42517468.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 自己以效果原因从卡组抽1张卡，记录实际抽卡数量h1。
	local h1=Duel.Draw(tp,1,REASON_EFFECT)
	-- 对方以效果原因从卡组抽1张卡，记录实际抽卡数量h2。
	local h2=Duel.Draw(1-tp,1,REASON_EFFECT)
	-- 若至少一方成功抽卡，中断当前效果处理，使之后的丢手卡与抽卡视为不同时处理（符合官方FAQ）。
	if h1>0 or h2>0 then Duel.BreakEffect() end
	local groundcollapse=false
	if h1>0 then
		-- 洗切自己的手卡以重置洗卡检测状态。
		Duel.ShuffleHand(tp)
		-- 让自己选择1张手卡以效果和丢弃原因丢弃。
		Duel.DiscardHand(tp,aux.TRUE,1,1,REASON_EFFECT+REASON_DISCARD)
		-- 获取自己刚才实际丢弃的手卡（用于判断是否属于「扰乱」(0xf)字段；因h1>0通常非空，严格来说无nil保护）。
		local dc=Duel.GetOperatedGroup():GetFirst()
		if dc:IsSetCard(0xf) then groundcollapse=true end
	end
	if h2>0 then
		-- 洗切对方的手卡以重置洗卡检测状态。
		Duel.ShuffleHand(1-tp)
		-- 让对方选择1张手卡以效果和丢弃原因丢弃。
		Duel.DiscardHand(1-tp,aux.TRUE,1,1,REASON_EFFECT+REASON_DISCARD)
	end
	-- 【真实缺陷 / YGO117】检查对方是否有可封锁的未使用怪兽区时，2参Duel.GetLocationCount(1-tp,LOCATION_MZONE)在ocgcore(libduel.cpp:1959-1960)默认uplayer=core.reason_player(<2)且reason=LOCATION_REASON_TOFIELD，会触发field.cpp:706的filter_must_use_mzone及field.cpp:773的EFFECT_MAX_MZONE检查。若对方受凯撒斗技场等限制干扰会误返回0并跳过封锁选择；应参照select_disablefield(libduel.cpp:3900)改为Duel.GetLocationCount(1-tp,LOCATION_MZONE,PLAYER_NONE,0)。
	if groundcollapse and Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 询问控制者是否要指定对方1处未使用的怪兽区域不能使用。
		and Duel.SelectYesNo(tp,aux.Stringid(42517468,0)) then  --"是否指定对方怪兽区域不能使用？"
		-- 中断当前效果处理，使区域封锁与前面的抽卡丢弃视为不同时处理。
		Duel.BreakEffect()
		-- 让控制者从对方怪兽区域选择1处未使用的可用空格，返回对应的区域位掩码。
		local zone=Duel.SelectDisableField(tp,1,0,LOCATION_MZONE,0)
		if tp==1 then
			zone=((zone&0xffff)<<16)|((zone>>16)&0xffff)
		end
		-- 那个区域直到对方回合结束时不能使用。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_DISABLE_FIELD)
		e1:SetValue(zone)
		e1:SetReset(RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
		-- 将指定区域不能使用的场地效果注册到控制者tp上，持续至对方回合结束。
		Duel.RegisterEffect(e1,tp)
	end
end
