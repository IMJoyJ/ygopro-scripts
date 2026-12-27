--シンクロ・フェローズ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：从卡组把以下怪兽各1只加入手卡。那之后，选自己1张手卡丢弃。
-- ●「废品同调士」
-- ●有「废品战士」「星尘龙」其中任意种的卡名记述的怪兽
-- ②：把墓地的这张卡除外，以自己场上1只同调怪兽为对象才能发动。那只怪兽的等级下降1星。并且再在这个回合让自己在通常召唤外加上只有1次，自己主要阶段可以把1只「同调士」怪兽召唤。
local s,id,o=GetID()
-- 注册卡片的记述卡名列表以及①发动检索丢弃效果e1、②墓地除外降星并追加通常召唤效果e2
function s.initial_effect(c)
	-- 记录这张卡效果文本中记述了「废品同调士」(63977008)、「废品战士」(60800381)和「星尘龙」(44508094)
	aux.AddCodeList(c,63977008,60800381,44508094)
	-- 这个卡名的卡在1回合只能发动1张。①：从卡组把以下怪兽各1只加入手卡。那之后，选自己1张手卡丢弃。●「废品同调士」●有「废品战士」「星尘龙」其中任意种的卡名记述的怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_HANDES_SELF)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，以自己场上1只同调怪兽为对象才能发动。那只怪兽的等级下降1星。并且再在这个回合让自己在通常召唤外加上只有1次，自己主要阶段可以把1只「同调士」怪兽召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"等级下降"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	-- ②效果的发动代价：将墓地的这张卡除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.lvtg)
	e2:SetOperation(s.lvop)
	c:RegisterEffect(e2)
end
-- 检索组合条件1的筛选函数：卡号为「废品同调士」(63977008)且能加入手卡的卡
function s.thfilter1(c)
	return c:IsCode(63977008) and c:IsAbleToHand()
end
-- 检索组合条件2的筛选函数：记述了「废品战士」(60800381)或「星尘龙」(44508094)、属于怪兽卡且能加入手卡的卡
function s.thfilter2(c)
	-- 判断卡片是否记述了「废品战士」或「星尘龙」其中任意一种卡名、为怪兽且能加入手卡
	return (aux.IsCodeListed(c,60800381) or aux.IsCodeListed(c,44508094)) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 整体候选卡筛选函数：满足条件1（废品同调士）或条件2（记述废品战士/星尘龙的怪兽）且能加入手卡的卡
function s.thfilter(c)
	-- 判断是否属于「废品同调士」或记述了「废品战士」/「星尘龙」的怪兽卡
	return (c:IsCode(63977008) or (aux.IsCodeListed(c,60800381) or aux.IsCodeListed(c,44508094)) and c:IsType(TYPE_MONSTER))
		and c:IsAbleToHand()
end
-- ①效果的目标与条件检查：确认卡组存在满足各1只组合条件的2张卡，并登记检索操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己卡组中所有符合s.thfilter条件的候选卡片组g
		local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
		-- 使用aux.gffcheck检查候选组g中是否存在恰好2张卡的子集，分别满足s.thfilter1和s.thfilter2
		return g:CheckSubGroup(aux.gffcheck,2,2,s.thfilter1,nil,s.thfilter2,nil)
	end
	-- 登记从自己卡组将2张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从卡组选出规定各1只的怪兽加入手卡并展示，那之后选自己1张手卡丢弃
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己卡组中所有符合s.thfilter条件的候选卡片组g
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	-- 再次检查卡组中是否仍存在满足组合条件的2张卡，若无则直接中止效果处理
	if not g:CheckSubGroup(aux.gffcheck,2,2,s.thfilter1,nil,s.thfilter2,nil) then return end
	-- 向发动玩家提示选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从候选组g中强制（不可取消）选出2张分别满足条件1和条件2的怪兽作为卡片组tg1
	local tg1=g:SelectSubGroup(tp,aux.gffcheck,false,2,2,s.thfilter1,nil,s.thfilter2,nil)
	-- 【静态误报 / YGO308】检查tg1是否选满2张；因第49行已有CheckSubGroup校验且第51行cancelable参数为false，正常运行下tg1非nil且必为2张卡，此处属于静态分析的防御性提醒（补写if tg1 and #tg1==2 then可更稳妥）
	if #tg1==2 then
		-- 将选中的2张怪兽以效果原因加入持有者手卡
		Duel.SendtoHand(tg1,nil,REASON_EFFECT)
		-- 向对方展示加入手卡的2张怪兽tg1
		Duel.ConfirmCards(1-tp,tg1)
		-- 中断当前效果处理，使检索与之后的丢弃手卡视为不同时处理（会影响时点判定）
		Duel.BreakEffect()
		-- 向发动玩家提示选择要丢弃的手卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
		-- 让发动玩家从自己手卡中选择1张卡作为待丢弃的卡片组dg
		local dg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_HAND,0,1,1,nil)
		-- 手动洗切发动玩家的手卡
		Duel.ShuffleHand(tp)
		-- 将选中的1张手卡以效果和丢弃原因送去墓地
		Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)
	end
end
-- ②效果的对象筛选函数：表侧表示、属于同调怪兽且当前等级大于1的怪兽
function s.lvfilter(c)
	return c:IsType(TYPE_SYNCHRO) and c:GetLevel()>1 and c:IsFaceup()
end
-- ②效果的目标与条件检查：取自己场上1只符合条件的同调怪兽为对象【存在真实脚本缺陷 / YGO304：if chkc分支缺少控制者限定chkc:IsControler(tp)】
function s.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 / YGO304】对象转移校验分支仅检查了chkc:IsLocation(LOCATION_MZONE)和s.lvfilter(chkc)，缺少chkc:IsControler(tp)单侧控制者限定，与卡文「自己场上1只同调怪兽」及同函数单侧IsExistingTarget/SelectTarget矛盾；若被转移对象的效果指派到对方场上的同调怪兽时会误判为合法对象；应补上chkc:IsControler(tp)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.lvfilter(chkc) end
	-- 发动条件检查：确认自己场上存在可取对象的同调怪兽，且本回合尚未适用过②效果的追加召唤标识
	if chk==0 then return Duel.IsExistingTarget(s.lvfilter,tp,LOCATION_MZONE,0,1,nil) and Duel.GetFlagEffect(tp,id)==0
		-- 继续确认发动玩家本回合能够进行通常召唤且拥有额外通常召唤的机会
		and Duel.IsPlayerCanSummon(tp) and Duel.IsPlayerCanAdditionalSummon(tp)
	end
	-- 向发动玩家提示选择作为效果对象的同调怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动玩家从自己怪兽区选择1只满足s.lvfilter的同调怪兽作为本次连锁的对象
	Duel.SelectTarget(tp,s.lvfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果的处理函数：若对象仍符合条件，则使其等级下降1星，并赋予本回合1次额外召唤「同调士」怪兽的机会
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁指定的对象同调怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsFaceup() and tc:IsType(TYPE_MONSTER) and tc:GetLevel()>1
		and not tc:IsImmuneToEffect(e) then
		-- 那只怪兽的等级下降1星。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetValue(-1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 检查玩家此时是否仍能通常召唤、是否有额外通常召唤机会且本回合尚未获得该追加召唤标识
		if Duel.IsPlayerCanSummon(tp) and Duel.IsPlayerCanAdditionalSummon(tp) and Duel.GetFlagEffect(tp,id)==0 then
			-- 并且再在这个回合让自己在通常召唤外加上只有1次，自己主要阶段可以把1只「同调士」怪兽召唤。
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetDescription(aux.Stringid(id,2))  --"使用「同调同伴」的效果召唤"
			e2:SetType(EFFECT_TYPE_FIELD)
			e2:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,0)
			e2:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
			-- 限定本次额外通常召唤仅适用于「同调士」(0x1017)字段的怪兽
			e2:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x1017))
			e2:SetReset(RESET_PHASE+PHASE_END)
			-- 将追加通常召唤机会的场地效果e2注册给发动玩家tp
			Duel.RegisterEffect(e2,tp)
			-- 为发动玩家tp注册持续至回合结束的标识效果id，防止同回合重复叠加该追加通常召唤效果
			Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
		end
	end
end
