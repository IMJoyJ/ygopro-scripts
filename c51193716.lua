--スーパークリティカル
local s,id,o=GetID()
-- 初始化卡牌效果：注册卡的发动及检索效果(e1)、骰子掷出检测的永续监听效果(e2)和掷出1时由掷骰子玩家发动的三选一诱发效果(e3)
function s.initial_effect(c)
	-- 这张卡的发动时，可以从卡组把1张有掷骰子效果的卡加入手卡。（这个卡名的卡在1回合只能发动1张）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 监听双方掷骰子事件，当有玩家掷出1点时为该玩家触发自定义单体事件以连锁发动后续效果
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_TOSS_DICE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetOperation(s.checkdice)
	c:RegisterEffect(e2)
	-- 1连锁1次，双方玩家掷出骰子的点数出现1的场合，在伤害步骤以外，那位玩家可以从以下效果选择1个发动：●选对方场上最多3只怪兽破坏；●选对方场上1只怪兽破坏，那之后选对方场上1只表侧表示怪兽效果无效；●从自己墓地把1只怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(0)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_CUSTOM+id)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_BOTH_SIDE+EFFECT_FLAG_EVENT_PLAYER)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e3:SetCondition(s.dicecon)
	e3:SetTarget(s.dicetg)
	e3:SetOperation(s.diceop)
	c:RegisterEffect(e3)
end
-- 过滤卡组中带有掷骰子效果分类且可以加入手卡的卡
function s.thfilter(c)
	-- 检查卡是否具有掷骰子(CATEGORY_DICE)效果属性且能够加入手卡
	return c:IsEffectProperty(aux.EffectCategoryFilter(CATEGORY_DICE)) and c:IsAbleToHand()
end
-- 卡的发动效果处理：若卡组存在满足条件的卡，玩家可选择检索1张有掷骰子效果的卡加入手卡
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检查己方卡组中是否存在满足条件(s.thfilter)的卡
	if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
		-- 询问控制者是否发动检索效果
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		-- 发送选择提示，要求玩家选择要加入手卡的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让控制者从卡组中选择1张满足条件的卡
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			-- 将选中的卡片加入手卡
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方玩家公开展示加入手卡的卡
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
-- 辅助函数：检查骰子结果数组dc在指定下标区间[from, to]内是否包含点数1
function s.hasone(dc,from,to)
	for i=from,to do
		if dc[i]==1 then return true end
	end
	return false
end
-- 骰子监听效果处理：解析双方各自掷骰子的数量与结果，若有玩家掷出1点则为其触发自定义事件
function s.checkdice(e,tp,eg,ep,ev,re,r,rp)
	local ct1=bit.band(ev,0xffff)
	local ct2=bit.rshift(ev,16)
	-- 获取本次掷骰子产生的所有点数结果并存入表dc
	local dc={Duel.GetDiceResult()}
	local c=e:GetHandler()
	if s.hasone(dc,1,ct1) then
		-- 为事件玩家ep在本卡上触发自定义单体事件（通知e3可发动）
		Duel.RaiseSingleEvent(c,EVENT_CUSTOM+id,re,r,rp,ep,0)
	end
	if ct2>0 and s.hasone(dc,ct1+1,ct1+ct2) then
		-- 为对方玩家1-ep在本卡上触发自定义单体事件（通知e3可发动）
		Duel.RaiseSingleEvent(c,EVENT_CUSTOM+id,re,r,rp,1-ep,0)
	end
end
-- 骰子三选一效果的发动条件：当前不处于伤害步骤及伤害计算时
function s.dicecon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的决斗阶段
	local ph=Duel.GetCurrentPhase()
	return ph~=PHASE_DAMAGE and ph~=PHASE_DAMAGE_CAL
end
-- 过滤怪兽卡（用于选定对方场上的怪兽）
function s.desfilter(c)
	return c:IsType(TYPE_MONSTER)
end
-- 过滤可被无效效果的表侧表示效果怪兽
function s.disfilter(c)
	-- 调用aux.NegateMonsterFilter检查怪兽是否为表侧表示且未被无效的效果怪兽
	return aux.NegateMonsterFilter(c)
end
-- 过滤可被玩家tp以该效果特殊召唤的怪兽
function s.spfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 过滤破坏目标怪兽：检查卡片组g中除该卡c外是否还存在可被无效效果的怪兽
function s.desleave(c,g)
	return g:IsExists(s.disfilter,1,c)
end
-- 骰子效果的目标与选项设置：判定3个选项的可选性，让发动玩家选择其一并设置对应操作信息
function s.dicetg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区是否存在至少1只怪兽（选项1条件）
	local b1=Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_MZONE,1,nil)
	-- 检查对方怪兽区是否存在至少2只怪兽（选项2条件之一）
	local b2=Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_MZONE,2,nil)
		-- 并且检查对方怪兽区是否存在至少1只可被无效的表侧表示效果怪兽（选项2条件之二）
		and Duel.IsExistingMatchingCard(s.disfilter,tp,0,LOCATION_MZONE,1,nil)
	-- 检查己方怪兽区是否有可用空位（选项3条件之一）
	local b3=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并且检查己方墓地是否存在可特殊召唤的怪兽（选项3条件之二）
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	if chk==0 then return b1 or b2 or b3 end
	-- 弹出选项界面让发动玩家从可用选项中选择要执行的效果分支
	local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(id,3),1},
		{b2,aux.Stringid(id,4),2},
		{b3,aux.Stringid(id,5),3})
	-- 将玩家所选的选项编号存入当前连锁的目标参数中
	Duel.SetTargetParam(op)
	if op==1 then
		e:SetCategory(CATEGORY_DESTROY)
		-- 获取对方怪兽区所有满足破坏条件的怪兽组
		local g=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil)
		-- 向引擎声明当前连锁将执行破坏对方怪兽的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	elseif op==2 then
		e:SetCategory(CATEGORY_DESTROY+CATEGORY_DISABLE)
		-- 获取对方怪兽区所有满足破坏条件的怪兽组
		local g=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil)
		-- 向引擎声明当前连锁将执行破坏对方怪兽的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	elseif op==3 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		-- 向引擎声明当前连锁将从己方墓地特殊召唤1只怪兽的操作信息
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
	end
end
-- 骰子三选一效果的处理函数：根据所选分支执行破坏最多3只怪兽、破坏1只并无效1只或墓地苏生
function s.diceop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁中读取之前记录的选项参数op
	local op=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	if op==1 then
		-- 获取对方怪兽区所有可作为破坏对象的怪兽
		local g=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil)
		if #g>0 then
			-- 发送选择提示，要求玩家选择要破坏的怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local sg=g:Select(tp,1,math.min(#g,3),nil)
			-- 在场上播放选中怪兽的高亮提示动画
			Duel.HintSelection(sg)
			-- 将选中的1～3只怪兽以效果破坏
			Duel.Destroy(sg,REASON_EFFECT)
		end
	elseif op==2 then
		-- 获取对方怪兽区所有满足破坏条件的怪兽组
		local g1=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil)
		if #g1>0 then
			local dg1=g1:Filter(s.desleave,nil,g1)
			local sg
			-- 发送选择提示，要求玩家选择要破坏的怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			if #dg1>0 then
				sg=dg1:Select(tp,1,1,nil)
			else
				sg=g1:Select(tp,1,1,nil)
			end
			-- 破坏选中的1只怪兽并判断是否成功破坏
			if Duel.Destroy(sg,REASON_EFFECT)>0 then
				-- 获取对方怪兽区中所有表侧表示且可被无效效果的怪兽
				local dg=Duel.GetMatchingGroup(s.disfilter,tp,0,LOCATION_MZONE,nil)
				if #dg>0 then
					-- 发送选择提示，要求玩家选择要无效效果的怪兽
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
					local tc=dg:Select(tp,1,1,nil):GetFirst()
					if tc:IsCanBeDisabledByEffect(e,true) then
						-- 使与目标怪兽tc相关的当前连锁效果无效化
						Duel.NegateRelatedChain(tc,RESET_TURN_SET)
						-- 选对方场上1只表侧表示怪兽的效果直到离开场上或变成里侧表示时无效
						local e1=Effect.CreateEffect(e:GetHandler())
						e1:SetType(EFFECT_TYPE_SINGLE)
						e1:SetCode(EFFECT_DISABLE)
						e1:SetReset(RESET_EVENT+RESETS_STANDARD)
						tc:RegisterEffect(e1)
						-- 使目标怪兽已发动及后续的效果处理无效化（直到离开场上或变成里侧表示）
						local e2=Effect.CreateEffect(e:GetHandler())
						e2:SetType(EFFECT_TYPE_SINGLE)
						e2:SetCode(EFFECT_DISABLE_EFFECT)
						e2:SetValue(RESET_TURN_SET)
						e2:SetReset(RESET_EVENT+RESETS_STANDARD)
						tc:RegisterEffect(e2)
					end
				end
			end
		end
	elseif op==3 then
		-- 若己方怪兽区已无空位则中止特殊召唤处理
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 发送选择提示，要求玩家选择要从墓地特殊召唤的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从己方墓地选择1只不受王家长眠之谷限制且可特召的怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		if #g>0 then
			-- 将选中的怪兽以表侧表示特殊召唤到己方场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
