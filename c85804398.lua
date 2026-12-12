--闇へ誘う太陽神
-- 效果：
-- 从手卡·卡组·场上（表侧表示）把1只「拉之翼神龙」怪兽送去墓地才能把这张卡发动。这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡发动的回合的自己主要阶段才能发动。从卡组把1只「太阳神」怪兽加入手卡。
-- ②：怪兽被战斗破坏的场合发动。破坏的怪兽的控制者受到那原本攻击力数值的伤害。自己墓地有「拉之翼神龙」存在的场合，再让自己回复1000基本分。
local s,id,o=GetID()
-- 初始化卡片效果：登记卡名「拉之翼神龙」，注册卡片发动效果（送墓「拉之翼神龙」怪兽）、①起动检索「太阳神」怪兽效果以及②战斗破坏时给予伤害并回复基本分的必发效果
function s.initial_effect(c)
	-- 记录这张卡的效果文本中记载了「拉之翼神龙」（卡号10000010）
	aux.AddCodeList(c,10000010)
	-- 从手卡·卡组·场上（表侧表示）把1只「拉之翼神龙」怪兽送去墓地才能把这张卡发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.cost)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡发动的回合的自己主要阶段才能发动。从卡组把1只「太阳神」怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"检索效果"
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.thcon)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：怪兽被战斗破坏的场合发动。破坏的怪兽的控制者受到那原本攻击力数值的伤害。自己墓地有「拉之翼神龙」存在的场合，再让自己回复1000基本分。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"伤害效果"
	e3:SetCategory(CATEGORY_DAMAGE+CATEGORY_RECOVER)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_BATTLE_DESTROYED)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.damcon)
	e3:SetTarget(s.damtg)
	e3:SetOperation(s.damop)
	c:RegisterEffect(e3)
end
-- 发动代价过滤函数：筛选手卡·卡组或场上表侧表示、可作为代价送去墓地的「拉之翼神龙」怪兽
function s.tgfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0x1f0) and c:IsType(TYPE_MONSTER) and c:IsAbleToGraveAsCost()
end
-- 卡片发动代价函数：从手卡·卡组·场上表侧表示选择1只「拉之翼神龙」怪兽送去墓地，并登记本回合已发动此卡的标记以供①效果判定
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己手卡·卡组或怪兽区存在至少1只（除自身外）可作为代价送去墓地的「拉之翼神龙」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 提示玩家选择要作为代价送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己手卡·卡组·怪兽区选择1只表侧表示的「拉之翼神龙」怪兽
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_MZONE,0,1,1,nil)
	-- 将选中的「拉之翼神龙」怪兽作为发动代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
	e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,EFFECT_FLAG_OATH,1)
end
-- ①效果发动条件：检查这张卡是否带有本回合发动时登记的标记
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)~=0
end
-- 检索过滤函数：筛选卡组中可加入手卡的「太阳神」怪兽
function s.thfilter(c)
	return c:IsSetCard(0x1ef) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ①效果目标函数：检查自己卡组是否存在可检索的「太阳神」怪兽，并设置加入手卡的操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己卡组存在至少1只可加入手卡的「太阳神」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记操作信息：宣告将从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理函数：从自己卡组选择1只「太阳神」怪兽加入手卡并给对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1只可加入手卡的「太阳神」怪兽
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「太阳神」怪兽因效果加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方确认加入手卡的卡
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 触发过滤函数：检查被战斗破坏的卡在场上原本是否为怪兽卡
function s.cfilter(c)
	return c:GetPreviousTypeOnField()&TYPE_MONSTER~=0
end
-- 伤害统计过滤函数：筛选原控制者为玩家p、原本攻击力大于0且已公开信息可计算伤害的怪兽
function s.calfilter(c,p)
	-- 确认该卡卡面记载的原本攻击力大于0、满足公开信息检查且破坏前的控制者为玩家p
	return c:GetTextAttack()>0 and aux.covcheck(c) and c:IsPreviousControler(p)
end
-- ②效果发动条件：检查本次战斗破坏事件中是否包含场上原本为怪兽的卡
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil)
end
-- ②效果目标函数：按回合玩家顺序统计双方因战破怪兽原本攻击力应受的伤害值，存入效果标签并登记伤害操作信息
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local pct,player=0,0
	local map={}
	-- 从当前回合玩家开始依次遍历双方玩家
	for p in aux.TurnPlayers() do
		local dmg=0
		local dg=eg:Filter(s.calfilter,nil,p)
		if dg:GetCount()>0 then
			dmg=dg:GetSum(Card.GetTextAttack)
			pct=pct+1
			player=p
		end
		map[p]=dmg
	end
	e:SetLabel(map[tp],map[1-tp])
	if pct==2 then player=PLAYER_ALL end
	if pct>0 then
		-- 登记操作信息：宣告将给予对应玩家（或双方）等于被破坏怪兽原本攻击力之和的伤害
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,player,map[tp]+map[1-tp])
	end
end
-- ②效果处理函数：按顺序结算双方伤害，若实际造成了伤害且自己墓地有「拉之翼神龙」则再让自己回复1000基本分
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	local dmg1,dmg2=e:GetLabel()
	local map={[tp]=dmg1,[1-tp]=dmg2}
	local res=false
	-- 从当前回合玩家开始依次遍历双方玩家以分别计算伤害
	for p in aux.TurnPlayers() do
		if map[p]>0 then
			-- 以分步方式给予玩家p对应数值的效果伤害，等待统一触发时点
			local dmg=Duel.Damage(p,map[p],REASON_EFFECT,true)
			res=res or dmg>0
		end
	end
	if res then
		-- 完成分步伤害计算并统一触发伤害相关时点
		Duel.RDComplete()
		-- 检查自己墓地是否存在「拉之翼神龙」（卡号10000010）
		if Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_GRAVE,0,1,nil,10000010) then
			-- 插入效果中断点，使回复基本分与前面的给予伤害视为不同时处理
			Duel.BreakEffect()
			-- 让自己因效果回复1000基本分
			Duel.Recover(tp,1000,REASON_EFFECT)
		end
	end
end
