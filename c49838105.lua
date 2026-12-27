--森羅の滝滑り
-- 效果：
-- 每次对方怪兽直接攻击宣言，可以把这张卡的效果发动。自己卡组最上面的卡翻开。翻开的卡是植物族怪兽的场合，那只怪兽送去墓地。不是的场合，那张卡回到卡组最下面。此外，只要这张卡在场上存在，自己的抽卡阶段时作为进行通常抽卡的代替，自己卡组最上面的卡翻开。翻开的卡是植物族怪兽的场合，那只怪兽送去墓地。不是的场合，那张卡加入手卡。
function c49838105.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 每次对方怪兽直接攻击宣言，可以把这张卡的效果发动。自己卡组最上面的卡翻开。翻开的卡是植物族怪兽的场合，那只怪兽送去墓地。不是的场合，那张卡回到卡组最下面。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(49838105,0))  --"翻开卡组"
	e2:SetCategory(CATEGORY_DECKDES)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c49838105.condition)
	e2:SetTarget(c49838105.target)
	e2:SetOperation(c49838105.operation)
	c:RegisterEffect(e2)
	-- 此外，只要这张卡在场上存在，自己的抽卡阶段时作为进行通常抽卡的代替，自己卡组最上面的卡翻开。翻开的卡是植物族怪兽的场合，那只怪兽送去墓地。不是的场合，那张卡加入手卡。（【真实遗漏】e3的SetCategory仅声明CATEGORY_TOHAND，漏声明CATEGORY_DECKDES与CATEGORY_SEARCH，且cftg未调用Duel.SetOperationInfo标注LOCATION_DECK）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(49838105,1))  --"抽卡代替"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PREDRAW)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c49838105.cfcon)
	e3:SetTarget(c49838105.cftg)
	e3:SetOperation(c49838105.cfop)
	c:RegisterEffect(e3)
end
-- e2发动条件：对方怪兽宣布直接攻击
function c49838105.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判定攻击怪兽由对方控制且没有攻击对象（即直接攻击宣言）
	return Duel.GetAttacker():IsControler(1-tp) and Duel.GetAttackTarget()==nil
end
-- e2目标检查：确认己方可以把卡组顶端的1张卡送去墓地
function c49838105.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家tp是否可以把卡组最上方1张卡送去墓地
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1) end
end
-- e2效果处理：翻开己方卡组最上方1张卡，植物族怪兽送去墓地，否则放到卡组最下方
function c49838105.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 再次确认玩家tp当前是否可以把卡组最上方1张卡送去墓地，否则终止处理
	if not Duel.IsPlayerCanDiscardDeck(tp,1) then return end
	-- 翻开己方卡组最上方1张卡给双方确认
	Duel.ConfirmDecktop(tp,1)
	-- 获取己方卡组最上方1张卡组成的卡片组
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	if tc:IsRace(RACE_PLANT) then
		-- 关闭紧接着这次送去墓地操作的洗卡检测，防止破坏卡组顺序
		Duel.DisableShuffleCheck()
		-- 若翻开的卡是植物族怪兽，以翻开效果将其送去墓地
		Duel.SendtoGrave(tc,REASON_EFFECT+REASON_REVEAL)
	else
		-- 若翻开的卡不是植物族怪兽，将其移到卡组最下面
		Duel.MoveSequence(tc,SEQ_DECKBOTTOM)
	end
end
-- e3发动条件：当前是己方回合
function c49838105.cfcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家是否为己方
	return tp==Duel.GetTurnPlayer()
end
-- e3目标检查：确认己方可以进行通常抽卡，并放弃本回合的通常抽卡（【真实遗漏】未设置CATEGORY_DECKDES/CATEGORY_TOHAND及LOCATION_DECK的SetOperationInfo）
function c49838105.cftg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方本回合是否可以进行通常抽卡
	if chk==0 then return aux.IsPlayerCanNormalDraw(tp) end
	-- 让己方放弃本回合的通常抽卡（即使效果处理时无法执行也不能恢复通常抽卡）
	aux.GiveUpNormalDraw(e,tp)
end
-- e3效果处理：翻开己方卡组最上方1张卡，植物族怪兽送去墓地，否则加入手卡并洗切手卡
function c49838105.cfop(e,tp,eg,ep,ev,re,r,rp)
	-- 若己方卡组数量为0则直接终止处理
	if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)==0 then return end
	-- 翻开己方卡组最上方1张卡给双方确认
	Duel.ConfirmDecktop(tp,1)
	-- 获取己方卡组最上方1张卡组成的卡片组
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	-- 关闭紧接着这次操作的洗卡检测
	Duel.DisableShuffleCheck()
	if tc:IsRace(RACE_PLANT) then
		-- 【真实遗漏 / YGO266 & YGO316】若翻开的卡是植物族怪兽，以翻开效果将其送去墓地。但e3的SetCategory仅写了CATEGORY_TOHAND，漏声明CATEGORY_DECKDES，且cftg未调用Duel.SetOperationInfo标注LOCATION_DECK。实际影响：依赖卡组送墓分类检测的卡（如《灰流丽》）可能无法正确连锁。正确思路：e3的SetCategory应补充CATEGORY_DECKDES，并在cftg补充对应的SetOperationInfo。
		Duel.SendtoGrave(tc,REASON_EFFECT+REASON_REVEAL)
	else
		-- 【真实遗漏 / YGO316】若翻开的卡不是植物族怪兽，将其以效果加入手卡。但e3的SetCategory仅声明了CATEGORY_TOHAND而未包含CATEGORY_SEARCH。实际影响：按ygopro规范从卡组翻开并加入手卡通常需包含CATEGORY_SEARCH，缺失可能影响对检索分类的检测。正确思路：e3的SetCategory应补充CATEGORY_SEARCH。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 手动洗切己方手卡并重置洗卡检测状态
		Duel.ShuffleHand(tp)
	end
end
