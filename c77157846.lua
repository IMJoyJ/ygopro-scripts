--暗翳の信仰者
-- 效果：
-- ←11 【灵摆】 11→
-- 自己不是灵摆怪兽不能灵摆召唤（这个效果不会被无效化）。
-- 攻击力1000以下的怪兽特殊召唤的场合（伤害步骤除外）：可以让这张卡回到手卡。「无明者 阴暗」的这个效果1回合只能使用1次。
--  【怪兽效果】
-- 自己灵摆区域有卡存在，这张卡在手卡存在的场合：可以把这张卡特殊召唤。
-- 可以支付1000基本分；自己手卡·场上（表侧表示）的1张灵摆怪兽卡破坏，那之后，可以从卡组把1只灵摆怪兽以表侧加入额外卡组。
-- 「无明者 阴暗」的每个怪兽效果1回合各能使用1次。
local s,id,o=GetID()
-- 初始化卡片效果：注册灵摆属性、灵摆限制效果e1、灵摆回收效果e2、手卡特召效果e3及怪兽破坏堆额外效果e4
function s.initial_effect(c)
	-- 为这张卡添加灵摆怪兽的通用属性（灵摆召唤与灵摆区域发动）
	aux.EnablePendulumAttribute(c)
	-- ①：自己不是灵摆怪兽不能灵摆召唤。这个效果不会被无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CAN_FORBIDDEN)
	e1:SetRange(LOCATION_PZONE)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	c:RegisterEffect(e1)
	-- ②：攻击力1000以下的怪兽特殊召唤的场合才能发动。这张卡回到手卡。（这个卡名的②的灵摆效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回到手卡"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.pthcon)
	e2:SetTarget(s.pthtg)
	e2:SetOperation(s.pthop)
	c:RegisterEffect(e2)
	-- ①：这张卡在手卡存在，自己的灵摆区域有卡存在的场合才能发动。这张卡特殊召唤。（这个卡名的①②的怪兽效果1回合各能使用1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_HAND)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.hspcon)
	e3:SetTarget(s.hsptg)
	e3:SetOperation(s.hspop)
	c:RegisterEffect(e3)
	-- ②：支付1000基本分才能发动。自己的手卡·场上（表侧表示）1张灵摆怪兽卡破坏。那之后，可以从卡组把1只灵摆怪兽表侧加入额外卡组。（这个卡名的①②的怪兽效果1回合各能使用1次）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,3))  --"破坏"
	e4:SetCategory(CATEGORY_DESTROY+CATEGORY_TOEXTRA)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+o*2)
	e4:SetCost(s.descost)
	e4:SetTarget(s.destg)
	e4:SetOperation(s.desop)
	c:RegisterEffect(e4)
end
-- 定义灵摆召唤限制函数：若尝试灵摆召唤且目标不是灵摆怪兽则禁止特殊召唤
function s.splimit(e,c,tp,sumtp,sumpos)
	if not c then return false end
	return not c:IsType(TYPE_PENDULUM) and bit.band(sumtp,SUMMON_TYPE_PENDULUM)==SUMMON_TYPE_PENDULUM
end
-- 定义灵摆回收触发筛选函数：表侧表示且攻击力在1000以下的怪兽
function s.pthfilter(c)
	return c:IsFaceup() and c:IsAttackBelow(1000)
end
-- 定义灵摆回收触发条件：本次特殊召唤成功的怪兽组eg中存在攻击力1000以下的表侧怪兽
function s.pthcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.pthfilter,1,nil)
end
-- 定义灵摆回收发动处理函数：检查自身能否回到手卡并登记回手操作信息
function s.pthtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 登记操作信息，表示预计将这张卡回到手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- 定义灵摆回收效果处理函数：若自身仍在连锁联系内且能回手，则回到手卡
function s.pthop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() and c:IsAbleToHand() then
		-- 以效果原因将这张卡回到持有者手卡
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
-- 定义手卡特召条件函数：自己的灵摆区域存在卡
function s.hspcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己灵摆区域的卡片数量是否大于0
	return Duel.GetMatchingGroupCount(aux.TRUE,tp,LOCATION_PZONE,0,nil)>0
end
-- 定义手卡特召发动处理函数的前半部分：检查自己怪兽区有空位且这张卡可被特殊召唤
function s.hsptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动时检查自己怪兽区域是否有可用的空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记操作信息，表示预计将这张卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 定义手卡特召效果处理函数：若自身仍在连锁联系内，则表侧表示特殊召唤到自己场上
function s.hspop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 以效果原因将这张卡表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义破坏效果的代价函数：检查并支付1000基本分
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己能否支付1000基本分
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	-- 支付1000基本分作为发动代价
	Duel.PayLPCost(tp,1000)
end
-- 定义破坏筛选函数：原本类型为灵摆且处于表侧表示或非公开区域（手卡等，IsFaceupEx）的卡
function s.desfilter(c)
	return c:GetOriginalType()&TYPE_PENDULUM~=0 and c:IsFaceupEx()
end
-- 定义加入额外筛选函数：同时具备灵摆与怪兽类型且能够加入额外卡组的卡
function s.tedfilter(c)
	return c:IsAllTypes(TYPE_PENDULUM+TYPE_MONSTER) and c:IsAbleToExtra()
end
-- 定义破坏效果的发动处理函数：检查可破坏对象，按手卡公开情况登记破坏操作信息，并登记从卡组表侧加入额外卡组的操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己手卡或场上是否存在满足条件的灵摆怪兽卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil) end
	-- 获取自己手卡与场上所有满足破坏条件的卡片组成卡片组dg
	local dg=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,nil)
	-- 检查自己手卡中是否存在未公开的卡
	if Duel.GetFieldGroup(tp,LOCATION_HAND,0):FilterCount(aux.NOT(Card.IsPublic),nil)>0 then
		-- 因手卡存在未公开卡，无法确定具体目标组，将targets设为nil并登记预计从手卡或场上破坏1张卡
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_HAND+LOCATION_ONFIELD)
	else
		if dg:FilterCount(Card.IsLocation,nil,LOCATION_HAND)>0 then
			-- 手卡已全部公开且含可破坏灵摆卡时，登记targets为dg并标明范围含手卡与场上
			Duel.SetOperationInfo(0,CATEGORY_DESTROY,dg,1,tp,LOCATION_HAND+LOCATION_ONFIELD)
		else
			-- 手卡中无可破坏灵摆卡时，登记targets为dg并标明范围仅在场上
			Duel.SetOperationInfo(0,CATEGORY_DESTROY,dg,1,tp,LOCATION_ONFIELD)
		end
	end
	-- 登记操作信息，表示预计从自己卡组把1张卡加入额外卡组
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,nil,1,tp,LOCATION_DECK)
end
-- 定义破坏效果的处理函数：选自己手卡或场上1张灵摆怪兽卡破坏，成功后可从卡组选1只灵摆怪兽表侧加入额外卡组
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示自己选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己从手卡或场上选择1张满足条件的灵摆怪兽卡
	local g=Duel.SelectMatchingCard(tp,s.desfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil)
	if g:GetCount()>0 then
		if g:FilterCount(Card.IsLocation,nil,LOCATION_ONFIELD)>0 then
			-- 若选中了场上的卡，则显示被选择提示动画
			Duel.HintSelection(g)
		end
		-- 以效果原因破坏选中的卡，并判断是否实际破坏成功
		if Duel.Destroy(g,REASON_EFFECT)>0
			-- 检查自己卡组中是否存在可表侧加入额外卡组的灵摆怪兽
			and Duel.IsExistingMatchingCard(s.tedfilter,tp,LOCATION_DECK,0,1,nil)
			-- 询问自己是否要从卡组把1只灵摆怪兽表侧加入额外卡组
			and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then  --"是否把卡加入额外卡组？"
			-- 提示自己选择要加入额外卡组的卡
			Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,5))  --"请选择加入额外卡组的卡"
			-- 让自己从卡组选择1只满足条件的灵摆怪兽
			local tg=Duel.SelectMatchingCard(tp,s.tedfilter,tp,LOCATION_DECK,0,1,1,nil)
			if tg:GetCount()>0 then
				-- 以效果原因将选中的灵摆怪兽表侧加入额外卡组。【诊断核实/YGO348属误报】第124行tg选自我方卡组（LOCATION_DECK），原持有者必然为tp，不会将对方原持有者的灵摆怪兽非法送入己方额外卡组；按脚本规范惯用法通常建议第2参数改写为nil
				Duel.SendtoExtraP(tg,tp,REASON_EFFECT)
			end
		end
	end
end
