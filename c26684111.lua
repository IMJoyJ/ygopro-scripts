--天空の聖水
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从卡组把1张「天空的圣域」发动或把有「天空的圣域」的卡名记述的1只怪兽加入手卡。那之后，场上或者墓地有「天空的圣域」存在的场合，自己可以回复自己场上的「许珀里翁」怪兽以及「代行者」怪兽数量×500基本分。
-- ②：有「天空的圣域」的卡名记述的自己怪兽被战斗破坏的场合，可以作为代替把墓地的这张卡除外。
function c26684111.initial_effect(c)
	-- 注册卡片记载了「天空的圣域」(56433456)的卡名信息，供其他依赖 aux.IsCodeListed 的效果检索或判定。
	aux.AddCodeList(c,56433456)
	-- ①：从卡组把1张「天空的圣域」发动或把有「天空的圣域」的卡名记述的1只怪兽加入手卡。那之后，场上或者墓地有「天空的圣域」存在的场合，自己可以回复自己场上的「许珀里翁」怪兽以及「代行者」怪兽数量×500基本分。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCountLimit(1,26684111)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c26684111.target)
	e1:SetOperation(c26684111.activate)
	c:RegisterEffect(e1)
	-- ②：有「天空的圣域」的卡名记述的自己怪兽被战斗破坏的场合，可以作为代替把墓地的这张卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,26684112)
	e2:SetTarget(c26684111.reptg)
	e2:SetValue(c26684111.repval)
	e2:SetOperation(c26684111.repop)
	c:RegisterEffect(e2)
end
-- 筛选函数(选项1)：检查卡组中的卡是否为「天空的圣域」(56433456)且其发动效果在当前局面下可被发动。
function c26684111.actfilter(c,tp)
	return c:IsCode(56433456) and c:GetActivateEffect():IsActivatable(tp,true,true)
end
-- 筛选函数(选项2)：检查卡组中的卡是否为记述了「天空的圣域」卡名且可加入手卡的怪兽。
function c26684111.thfilter(c)
	-- 判定条件：属于怪兽卡、文本记述了「天空的圣域」(56433456)且可以加入手卡。
	return c:IsType(TYPE_MONSTER) and aux.IsCodeListed(c,56433456) and c:IsAbleToHand()
end
-- ①效果的发动检查函数：检查卡组中是否存在可发动的「天空的圣域」或可检索的记述怪兽，满足其一即可发动。
function c26684111.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在可发动的「天空的圣域」。
	local b1=Duel.IsExistingMatchingCard(c26684111.actfilter,tp,LOCATION_DECK,0,1,nil,tp)
	-- 检查自己卡组是否存在可加入手卡的记述了「天空的圣域」卡名的怪兽。
	local b2=Duel.IsExistingMatchingCard(c26684111.thfilter,tp,LOCATION_DECK,0,1,nil)
	if chk==0 then return b1 or b2 end
end
-- 回复量统计筛选函数：筛选自己场上表侧表示的「代行者」(0x44)或「许珀里翁」(0x16f)怪兽。
function c26684111.recfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x44,0x16f)
end
-- ①效果的处理函数：按当前可用分支让玩家选择直接发动「天空的圣域」或检索相关怪兽；处理完毕后，若场上或墓地存在「天空的圣域」且场上有对应怪兽，则可选回复基本分。
function c26684111.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 重新检查自己卡组是否存在可发动的「天空的圣域」。
	local b1=Duel.IsExistingMatchingCard(c26684111.actfilter,tp,LOCATION_DECK,0,1,nil,tp)
	-- 重新检查自己卡组是否存在可加入手卡的记述了「天空的圣域」卡名的怪兽。
	local b2=Duel.IsExistingMatchingCard(c26684111.thfilter,tp,LOCATION_DECK,0,1,nil)
	local off=1
	local ops,opval={},{}
	if b1 then
		ops[off]=aux.Stringid(26684111,0)  --"把「天空的圣域」发动"
		opval[off]=0
		off=off+1
	end
	if b2 then
		ops[off]=aux.Stringid(26684111,1)  --"把怪兽加入手卡"
		opval[off]=1
		off=off+1
	end
	-- 根据当前可用的选项列表，让玩家选择要执行的效果分支并转为1起始索引。
	local op=Duel.SelectOption(tp,table.unpack(ops))+1
	local sel=opval[op]
	local resolve=false
	if sel==0 then
		-- 向自己发送提示信息，要求选择要操作的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
		-- 让自己从卡组选择1张可发动的「天空的圣域」。
		local g=Duel.SelectMatchingCard(tp,c26684111.actfilter,tp,LOCATION_DECK,0,1,1,nil,tp)
		local tc=g:GetFirst()
		if tc then
			local te=tc:GetActivateEffect()
			-- 获取自己场地区域当前已存在的场地魔法卡。
			local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
			if fc then
				-- 若自己场地区域已有场地魔法，则按规则将其送去墓地。
				Duel.SendtoGrave(fc,REASON_RULE)
				-- 中断当前效果，使旧场地送墓与新场地移至场上视为不同时处理。
				Duel.BreakEffect()
			end
			-- 将选中的「天空的圣域」正面表侧移至自己场地区域并立刻适用其效果。
			Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
			te:UseCountLimit(tp,1,true)
			local tep=tc:GetControler()
			local cost=te:GetCost()
			if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
			-- 手动触发场地魔法发动事件(4179255)，使依赖场地发动时点的效果能够正常响应。
			Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
			resolve=true
		end
	else
		-- 向自己发送提示信息，要求选择要加入手卡的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让自己从卡组选择1只满足检索条件的怪兽。
		local g=Duel.SelectMatchingCard(tp,c26684111.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			-- 将选中的怪兽以效果原因加入自己手卡。
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方展示确认刚才从卡组加入手卡的怪兽。
			Duel.ConfirmCards(1-tp,g)
			resolve=true
		end
	end
	-- 检查双方场上或墓地中是否存在作为环境卡生效的「天空的圣域」(56433456)。
	local check=Duel.IsEnvironment(56433456,PLAYER_ALL,LOCATION_ONFIELD+LOCATION_GRAVE)
	-- 统计自己怪兽区中表侧表示的「代行者」及「许珀里翁」怪兽数量。
	local ct=Duel.GetMatchingGroupCount(c26684111.recfilter,tp,LOCATION_MZONE,0,nil)
	-- 若前段效果已成功处理、场地/墓地存在「天空的圣域」且符合条件的怪兽数量大于0，则询问自己是否回复基本分。
	if resolve and check and ct>0 and Duel.SelectYesNo(tp,aux.Stringid(26684111,2)) then  --"是否回复基本分？"
		-- 中断当前效果，使后续的回复基本分与前段的发动/检索处理视为不同时处理。
		Duel.BreakEffect()
		-- 使自己回复对应怪兽数量×500的基本分。[真实缺陷/YGO402] e1 的 SetCategory 仅设置为 CATEGORY_SEARCH+CATEGORY_TOHAND，未包含 CATEGORY_RECOVER；虽然回复是满足条件时的可选后续处理，但仍属于 e1 效果明确可能执行的操作，遗漏会导致依赖 CATEGORY_RECOVER 判定的效果或 AI 漏判，正确写法应在 e1:SetCategory 中补上 CATEGORY_RECOVER。
		Duel.Recover(tp,ct*500,REASON_EFFECT)
	end
end
-- ②效果的代替对象筛选函数：筛选自己场上表侧表示、记述了「天空的圣域」卡名且即将被战斗破坏（非代替破坏）的怪兽。
function c26684111.repfilter(c,tp)
	-- 判定怪兽为表侧表示且文本记述了「天空的圣域」(56433456)。
	return c:IsFaceup() and aux.IsCodeListed(c,56433456)
		and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsReason(REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
end
-- ②效果的代替破坏检查与询问函数：确认墓地的这张卡可被除外且事件组内存在受保护的怪兽，并询问玩家是否适用代替破坏。
function c26684111.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(c26684111.repfilter,1,nil,tp) end
	-- 询问自己是否使用墓地这张卡的效果来代替破坏。
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
-- ②效果的代替范围判定函数：对事件中的每张待破坏卡再次调用 repfilter 确认是否受这张卡代替破坏保护。
function c26684111.repval(e,c)
	return c26684111.repfilter(c,e:GetHandlerPlayer())
end
-- ②效果的代替处理函数：将墓地的这张卡以表侧表示效果除外以代替破坏。
function c26684111.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 将墓地的这张卡以表侧表示效果除外(REASON_EFFECT)。
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
end
