--無敵のロケット戦士
local s,id,o=GetID()
-- 初始化卡片效果：登记「时间黑魔术师」卡名记述，注册手卡特召并降攻的起动效果(e1)、不被效果破坏的永续效果(e2)以及攻击宣言时检索4星战士族的诱发效果(e3)
function s.initial_effect(c)
	-- 登记本卡效果文本中记述有「时间黑魔术师」(40235813)的卡名
	aux.AddCodeList(c,40235813)
	-- ①：从卡组把1张有「时间黑魔术师」的卡名记述的魔法·陷阱卡送去墓地才能发动。这张卡从手卡特殊召唤。那之后，可以选对方场上1只表侧表示怪兽攻击力下降1500。这个效果发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，不会被效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ③：这张卡攻击宣言时才能发动。从卡组把1只4星战士族怪兽加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetCountLimit(1,id+o)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
end
-- 过滤函数：判断是否为记述有「时间黑魔术师」卡名且可作为代价送去墓地的魔法·陷阱卡
function s.costfilter(c)
	-- 检查卡片是否记述「时间黑魔术师」、属于魔法或陷阱卡且能作为代价送去墓地
	return aux.IsCodeListed(c,40235813) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGraveAsCost()
end
-- e1的发动代价：从自己卡组选择1张记述有「时间黑魔术师」的魔法·陷阱卡送去墓地
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动代价时确认自己卡组存在满足s.costfilter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向玩家发送提示：选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己卡组选择1张满足s.costfilter条件的卡
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 将选中的卡作为发动代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- e1的效果对象检查：确认自己怪兽区有空位且本卡可从手卡特殊召唤
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件时确认自己怪兽区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：将特殊召唤手卡中的本卡
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- e1的效果处理：特召本卡，之后可选使对方场上1只表侧怪兽攻击力下降1500，并施加本回合只能从额外卡组特召融合怪兽的限制
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认本卡仍与当前连锁相关并将其表侧表示特殊召唤到自己场上
	if c:IsRelateToChain() and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0
		-- 检查对方怪兽区域是否存在表侧表示怪兽
		and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil)
		-- 询问玩家是否选择让对方场上1只表侧表示怪兽攻击力下降1500
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		-- 插入效果处理断点，使特殊召唤与降低攻击力视为不同时处理
		Duel.BreakEffect()
		-- 向玩家发送提示：选择表侧表示的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		-- 让玩家从对方怪兽区域选择1只表侧表示怪兽
		local g=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
		if g:GetCount()>0 then
			-- 显示所选怪兽被选为对象的动画提示
			Duel.HintSelection(g)
			local tc=g:GetFirst()
			-- 那只对方场上的表侧表示怪兽的攻击力下降1500。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetValue(-1500)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
	-- 这个效果发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(s.splimit)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 将本回合从额外卡组特殊召唤的限制效果注册给玩家tp
	Duel.RegisterEffect(e2,tp)
end
-- 特殊召唤限制条件：禁止从额外卡组特殊召唤非融合怪兽的卡
function s.splimit(e,c)
	return not c:IsType(TYPE_FUSION) and c:IsLocation(LOCATION_EXTRA)
end
-- 过滤函数：判断是否为4星战士族且可加入手卡的怪兽
function s.thfilter(c)
	return c:IsRace(RACE_WARRIOR) and c:IsLevel(4) and c:IsAbleToHand()
end
-- e3的效果对象检查：确认自己卡组存在4星战士族怪兽并设置检索操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在满足s.thfilter条件的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：将从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- e3的效果处理：从自己卡组选择1只4星战士族怪兽加入手卡并展示给对方
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示：选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1只满足s.thfilter条件的怪兽
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家确认展示加入手卡的怪兽
		Duel.ConfirmCards(1-tp,g)
	end
end
