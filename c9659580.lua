--方界業
-- 效果：
-- ①：这张卡的发动时，可以以「方界胤 毗贾姆」以外的自己场上1只「方界」怪兽为对象。那个场合，从手卡·卡组把「方界胤 毗贾姆」任意数量送去墓地。那之后，作为对象的怪兽的攻击力上升这个效果送去墓地的怪兽数量×800。
-- ②：对方回合「方界」怪兽的效果让「方界胤 毗贾姆」特殊召唤的场合发动。这张卡送去墓地，对方基本分变成一半。
-- ③：把墓地的这张卡除外才能发动。从卡组把1只「方界」怪兽加入手卡。
function c9659580.initial_effect(c)
	-- ①：这张卡的发动时，可以以「方界胤 毗贾姆」以外的自己场上1只「方界」怪兽为对象。那个场合，从手卡·卡组把「方界胤 毗贾姆」任意数量送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c9659580.target)
	c:RegisterEffect(e1)
	-- ②：对方回合「方界」怪兽的效果让「方界胤 毗贾姆」特殊召唤的场合发动。这张卡送去墓地，对方基本分变成一半。【缺陷提示：该效果 e2 未设置 SetCategory(CATEGORY_TOGRAVE)（也未设置 SetTarget/SetOperationInfo），且 lpcon 直接调用 re:GetHandler() 未对 re 判空】
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9659580,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c9659580.lpcon)
	e2:SetOperation(c9659580.lpop)
	c:RegisterEffect(e2)
	-- ③：把墓地的这张卡除外才能发动。从卡组把1只「方界」怪兽加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(9659580,2))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_GRAVE)
	-- 设置效果③的发动代价为将墓地的这张卡除外（aux.bfgcost）
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(c9659580.thtg)
	e3:SetOperation(c9659580.thop)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选卡名为「方界胤 毗贾姆」（15610297）且可以被送去墓地的卡
function c9659580.tgfilter(c)
	return c:IsCode(15610297) and c:IsAbleToGrave()
end
-- 过滤函数：筛选表侧表示、「方界」字段（0xe3）且卡名不是「方界胤 毗贾姆」（15610297）的卡
function c9659580.filter(c)
	return c:IsFaceup() and c:IsSetCard(0xe3) and not c:IsCode(15610297)
end
-- 效果①的目标函数：发动时可选是否以自己场上1只「方界胤 毗贾姆」以外的「方界」怪兽为对象并从手卡·卡组将「方界胤 毗贾姆」送去墓地，否则仅作为永续魔法表侧发动
function c9659580.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c9659580.filter(chkc) end
	if chk==0 then return true end
	-- 检查自己怪兽区域是否存在可成为对象的「方界胤 毗贾姆」以外的表侧表示「方界」怪兽
	if Duel.IsExistingTarget(c9659580.filter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查自己手卡·卡组是否存在可送去墓地的「方界胤 毗贾姆」
		and Duel.IsExistingMatchingCard(c9659580.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil)
		-- 询问玩家是否发动可选的取对象效果（“是否以「方界」怪兽为对象发动？”）
		and Duel.SelectYesNo(tp,aux.Stringid(9659580,0)) then  --"是否以「方界」怪兽为对象发动？"
		e:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_TOGRAVE)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		e:SetOperation(c9659580.activate)
		-- 选择自己怪兽区域1只「方界胤 毗贾姆」以外的表侧表示「方界」怪兽作为效果对象
		Duel.SelectTarget(tp,c9659580.filter,tp,LOCATION_MZONE,0,1,1,nil)
		-- 登记送去墓地的操作信息（注：此处位置仅填了 LOCATION_DECK，未同时包含 LOCATION_HAND，略不严谨）
		Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
	else
		e:SetCategory(0)
		e:SetProperty(0)
		e:SetOperation(nil)
	end
end
-- 效果①的处理函数：从手卡·卡组选1张以上「方界胤 毗贾姆」送去墓地，若有实际送入墓地的数量且对象仍在场表侧表示，则中断时点后使其攻击力上升送去墓地数量×800
function c9659580.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者发送选择提示：“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从手卡·卡组选择1至99张可送去墓地的「方界胤 毗贾姆」
	local g=Duel.SelectMatchingCard(tp,c9659580.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,99,nil)
	-- 将选中的「方界胤 毗贾姆」作为效果送去墓地，并判断是否成功送去至少1张
	if Duel.SendtoGrave(g,REASON_EFFECT)~=0 then
		-- 获取上一操作（送去墓地）实际操作的卡片组
		local og=Duel.GetOperatedGroup()
		local n=og:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)
		-- 获取效果①发动时指定的对象怪兽
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) and tc:IsFaceup() and n>0 then
			-- 中断当前效果处理，使之后的攻击力上升视为与送去墓地不同时处理
			Duel.BreakEffect()
			-- 那之后，作为对象的怪兽的攻击力上升这个效果送去墓地的怪兽数量×800。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(n*800)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
-- 效果②的发动条件函数：检查是否为对方回合且由「方界」怪兽的效果将「方界胤 毗贾姆」特殊召唤成功（注：未对 re 判空，若触发事件无效果来源可能导致空引用错误）
function c9659580.lpcon(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	-- 判断当前是否为对方回合、触发来源是否为怪兽效果且其发动卡属于「方界」字段（0xe3）
	return Duel.GetTurnPlayer()~=tp and re:IsActiveType(TYPE_MONSTER) and rc and rc:IsSetCard(0xe3)
		and eg:IsExists(Card.IsCode,1,nil,15610297)
end
-- 效果②的处理函数：若这张卡仍与效果关联且被作为效果送入墓地，则将对方基本分减半（向上取整）
function c9659580.lpop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【缺陷 YGO402】检查这张卡仍与效果关联并将其送去墓地；但效果 e2 漏写了 e2:SetCategory(CATEGORY_TOGRAVE)（也未在 SetTarget 中调用 Duel.SetOperationInfo 登记自身送墓），导致依赖 SetCategory/OperationInfo 判定送墓效果的相关检测无法识别 e2。应在 e2 注册时补充 e2:SetCategory(CATEGORY_TOGRAVE) 及对应的 SetTarget/SetOperationInfo。
	if c:IsRelateToEffect(e) and Duel.SendtoGrave(c,REASON_EFFECT)~=0 and c:IsLocation(LOCATION_GRAVE) then
		-- 将对方的基本分设置为当前基本分的一半（使用 math.ceil 向上取整）
		Duel.SetLP(1-tp,math.ceil(Duel.GetLP(1-tp)/2))
	end
end
-- 过滤函数：筛选卡组中「方界」字段（0xe3）、怪兽类型且可加入手卡的卡
function c9659580.thfilter(c)
	return c:IsSetCard(0xe3) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 效果③的目标函数：检查卡组是否存在可检索的「方界」怪兽并登记加入手卡的操作信息
function c9659580.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动校验：检查自己卡组是否存在至少1只可加入手卡的「方界」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c9659580.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记从自己卡组将1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果③的处理函数：从卡组选择1只「方界」怪兽加入手卡并向对方展示确认
function c9659580.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者发送选择提示：“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1只可加入手卡的「方界」怪兽
	local g=Duel.SelectMatchingCard(tp,c9659580.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「方界」怪兽作为效果加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示刚加入手卡的「方界」怪兽以供确认
		Duel.ConfirmCards(1-tp,g)
	end
end
