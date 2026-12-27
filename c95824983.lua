--電気海月－フィサリア－
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从手卡·卡组以及自己场上的表侧表示的卡之中把1张「海」送去墓地才能发动。从手卡把1只水属性怪兽特殊召唤。
-- ②：场上有「海」存在，对方把魔法·怪兽的效果发动时才能发动。那个效果无效。那之后，可以让这张卡的攻击力·守备力上升600。
function c95824983.initial_effect(c)
	-- 在卡片代码列表中记录「海」（22702055），表明本卡文本记载了该卡名
	aux.AddCodeList(c,22702055)
	-- ①：从自己的手卡·卡组·场上（表侧表示）把1张「海」送去墓地才能发动。从手卡把1只水属性怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(95824983,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,95824983)
	e1:SetCost(c95824983.spcost)
	e1:SetTarget(c95824983.sptg)
	e1:SetOperation(c95824983.spop)
	c:RegisterEffect(e1)
	-- ②：场上有「海」存在，对方把魔法·怪兽的效果发动时才能发动。那个效果无效。那之后，可以让这张卡的攻击力·守备力上升600。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(95824983,1))
	-- 【真实脚本缺陷（YGO402/YGO316）】e2的SetCategory错写为CATEGORY_NEGATE+CATEGORY_DESTROY（疑似复制模板残留）。卡文②是无效对方魔法·怪兽的「效果」（非无效发动、也不破坏），实际distg声明的是CATEGORY_DISABLE且disop调用的是Duel.NegateEffect。影响：与卡文、Operation及SetOperationInfo均不一致，会导致依赖GetCategory检测效果分类的判定出错。正确思路：改为e2:SetCategory(CATEGORY_DISABLE)
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetCountLimit(1,95824984)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c95824983.discon)
	e2:SetTarget(c95824983.distg)
	e2:SetOperation(c95824983.disop)
	c:RegisterEffect(e2)
end
-- 效果①的cost过滤条件：卡名为「海」（22702055）、可作为cost送去墓地，且若在场上则必须为表侧表示
function c95824983.cfilter(c)
	return c:IsCode(22702055) and c:IsAbleToGraveAsCost() and (not c:IsOnField() or c:IsFaceup())
end
-- 效果①的cost函数：检查并让玩家从手卡·卡组·自己场上表侧表示的卡中选1张「海」送去墓地
function c95824983.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查（chk==0）：确认手卡·卡组或自己场上存在至少1张满足cfilter的「海」
	if chk==0 then return Duel.IsExistingMatchingCard(c95824983.cfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_ONFIELD,0,1,nil) end
	-- 向操作玩家发送选择提示信息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让操作玩家从手卡·卡组·自己场上选择1张满足cfilter的「海」
	local g=Duel.SelectMatchingCard(tp,c95824983.cfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_ONFIELD,0,1,1,nil)
	-- 将选中的「海」作为cost送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 效果①的特殊召唤过滤条件：水属性且可按正常手续特殊召唤的怪兽
function c95824983.spfilter(c,e,tp)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果①的发动检查与信息设置：确认自己主要怪兽区有空位且手卡有可特召的水属性怪兽，并设置特殊召唤操作信息
function c95824983.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查（chk==0）：确认自己主要怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 同时确认手卡中存在至少1只满足spfilter的水属性怪兽
		and Duel.IsExistingMatchingCard(c95824983.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 效果①的处理函数：若怪兽区仍有空位，则从手卡选择1只水属性怪兽特殊召唤
function c95824983.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时若自己主要怪兽区已无空位，则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
	-- 向操作玩家发送选择提示信息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让操作玩家从手卡选择1只满足spfilter的水属性怪兽
	local g=Duel.SelectMatchingCard(tp,c95824983.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的水属性怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 效果②的发动条件：检查场上存在「海」的场地环境、发动效果的是对方、发动类型为魔法或怪兽效果，且该连锁效果可以被无效
function c95824983.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前场地环境是否为「海」（22702055）
	return Duel.IsEnvironment(22702055)
		-- 检查触发连锁的玩家是否为对方、该效果是否属于魔法或怪兽效果，以及该连锁是否可被无效化
		and ep==1-tp and re:IsActiveType(TYPE_SPELL+TYPE_MONSTER) and Duel.IsChainDisablable(ev)
end
-- 效果②的对象与操作信息函数：无额外发动限制，声明将连锁中的该卡效果无效
function c95824983.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：声明将eg对应的1个连锁效果无效（CATEGORY_DISABLE）。注意此处与第20行e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)不匹配，属YGO316真实缺陷，应将第20行SetCategory改为CATEGORY_DISABLE
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- 效果②的处理函数：无效该连锁效果；成功且本卡仍表侧在场关联时，可询问玩家是否中断时点并让本卡攻击力·守备力上升600
function c95824983.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 使连锁ev的效果无效，并确认成功后本卡仍与该效果关联且为表侧表示
	if Duel.NegateEffect(ev) and c:IsRelateToEffect(e) and c:IsFaceup()
		-- 询问操作玩家是否选择上升这张卡的攻击力·守备力
		and Duel.SelectYesNo(tp,aux.Stringid(95824983,2)) then  --"是否上升攻击力·守备力？"
		-- 中断当前效果处理（那之后），使后续攻守上升与前段无效处理视为不同时发生
		Duel.BreakEffect()
		-- 让这张卡的攻击力·守备力上升600。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(600)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		c:RegisterEffect(e2)
	end
end
