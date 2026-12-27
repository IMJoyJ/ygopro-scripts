--エヴォリューション・レザルト・バースト
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：从卡组把1张「超载融合」加入手卡。这个回合中，「超载融合」的效果用6只以上的怪兽为素材作融合召唤的场合，那只怪兽在这个回合在同1次的战斗阶段中可以作出最多有那些作为融合素材的怪兽数量的攻击。这张卡的发动后，直到回合结束时自己不用魔法卡的效果不能把怪兽特殊召唤。
function c78217065.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：从卡组把1张「超载融合」加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,78217065+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c78217065.target)
	e1:SetOperation(c78217065.activate)
	c:RegisterEffect(e1)
end
-- 过滤卡组中卡号为 3659803（「超载融合」）且可以加入手卡的卡。
function c78217065.thfilter(c)
	return c:IsCode(3659803) and c:IsAbleToHand()
end
-- 效果发动校验：检查卡组是否存在「超载融合」并设置检索加入手卡的操作信息。
function c78217065.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 校验自己卡组是否存在至少1张可以加入手卡的「超载融合」。
	if chk==0 then return Duel.IsExistingMatchingCard(c78217065.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预计从自己卡组把1张卡加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果处理：从卡组检索1张「超载融合」加入手卡并给对方确认，然后注册本回合对「超载融合」6只以上素材融合召唤追加攻击次数的延迟效果，并注册直到回合结束时的特召限制。
function c78217065.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1张「超载融合」。
	local g=Duel.SelectMatchingCard(tp,c78217065.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因把选出的「超载融合」加入手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示确认加入手卡的「超载融合」。
		Duel.ConfirmCards(1-tp,g)
	end
	-- 这个回合中，「超载融合」的效果用6只以上的怪兽为素材作融合召唤的场合，那只怪兽在这个回合在同1次的战斗阶段中可以作出最多有那些作为融合素材的怪兽数量的攻击。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c78217065.excon)
	e1:SetOperation(c78217065.exop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将监听「超载融合」融合召唤成功的延迟永续效果 e1 注册给玩家 tp（持续至回合结束阶段）。
	Duel.RegisterEffect(e1,tp)
	if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
	-- 这张卡的发动后，直到回合结束时自己不用魔法卡的效果不能把怪兽特殊召唤。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(c78217065.splimit)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 将限制自己只能用魔法卡效果特殊召唤怪兽的效果 e2 注册给玩家 tp（持续至回合结束阶段）。
	Duel.RegisterEffect(e2,tp)
end
-- 过滤本次特殊召唤中素材数量在6只以上的融合召唤出场的融合怪兽。
function c78217065.cfilter(c)
	return c:IsType(TYPE_FUSION) and c:IsSummonType(SUMMON_TYPE_FUSION) and c:GetMaterialCount()>=6
end
-- 监听回调的发动条件：引起特殊召唤的效果来源为「超载融合」（3659803）且本次召唤卡片组中存在以6只以上怪兽为素材融合召唤的融合怪兽。
function c78217065.excon(e,tp,eg,ep,ev,re,r,rp)
	return re and re:GetHandler():IsCode(3659803) and eg:IsExists(c78217065.cfilter,1,nil)
end
-- 监听回调的处理：从本次召唤成功的卡片组中取得符合条件的融合怪兽，为其赋予最多素材数量次的攻击效果。
function c78217065.exop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:Filter(c78217065.cfilter,nil):GetFirst()
	-- 那只怪兽在这个回合在同1次的战斗阶段中可以作出最多有那些作为融合素材的怪兽数量的攻击（额外增加素材数量-1次攻击）。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EXTRA_ATTACK)
	e1:SetValue(tc:GetMaterialCount()-1)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc:RegisterEffect(e1)
end
-- 特殊召唤限制回调：判断是否禁止本次特殊召唤（允许魔法卡效果进行的特殊召唤）。
function c78217065.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- 【缺陷/YGO389】EFFECT_CANNOT_SPECIAL_SUMMON 的 SetTarget 回调直接解引用第 7 参数 se 而缺少判空保护；在非连锁规则特召或 IsPlayerCanSpecialSummon* 校验路径中 se 可能为 nil，导致运行时 Lua 报错，且按卡文规则特召同样应被禁止。正确写法：return not se or not se:GetHandler():IsType(TYPE_SPELL)。
	return not se:GetHandler():IsType(TYPE_SPELL)
end
