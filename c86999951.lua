--結晶神ティスティナ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。对方场上的怪兽全部变成里侧守备表示。那之后，可以把对方场上的表侧表示卡全部送去墓地。
-- ②：这张卡被对方破坏的场合才能发动。对方场上的怪兽全部变成里侧守备表示。那之后，可以把对方场上的表侧表示卡全部送去墓地。
local s,id=GetID()
-- 注册卡片的两个发动型效果：e1 为自己主要阶段发动的起动效果（①效果），e2 为被对方破坏场合触发的诱发选发效果（②效果），两者共用目标检测 s.target 与处理函数 s.operation
function s.initial_effect(c)
	-- ①：自己主要阶段才能发动。对方场上的怪兽全部变成里侧守备表示。那之后，可以把对方场上的表侧表示卡全部送去墓地。[脚本缺陷 YGO402] SetCategory 仅写了 CATEGORY_POSITION+CATEGORY_MSET，漏写了 CATEGORY_TOGRAVE，因为共享的 s.operation 中含有可选的送去墓地处理，应补充 +CATEGORY_TOGRAVE。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- ②：这张卡被对方破坏的场合才能发动。对方场上的怪兽全部变成里侧守备表示。那之后，可以把对方场上的表侧表示卡全部送去墓地。[脚本缺陷 YGO402] 同样共用 s.operation 却未在 SetCategory 中包含 CATEGORY_TOGRAVE，建议一并补充 +CATEGORY_TOGRAVE。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.condition)
	e2:SetTarget(s.target)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)
end
-- 定义②效果的发动条件 s.condition：检查破坏这张卡的效果/战斗操作玩家为对方（rp==1-tp）且这张卡被破坏前的控制者为自己（IsPreviousControler(tp)）
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and e:GetHandler():IsPreviousControler(tp)
end
-- 定义①②效果共用的发动检测函数 s.target：检查对方怪兽区是否存在可变成里侧表示的怪兽，并声明改变表示形式的操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认对方怪兽区至少存在1只可以变成里侧表示（Card.IsCanTurnSet）的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsCanTurnSet,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方怪兽区当前所有可以变成里侧表示的怪兽卡片组 g
	local g=Duel.GetMatchingGroup(Card.IsCanTurnSet,tp,0,LOCATION_MZONE,nil)
	-- 声明本次连锁的操作信息为改变表示形式（CATEGORY_POSITION），对象为卡片组 g 及其数量
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,g:GetCount(),0,0)
end
-- 定义①②效果共用的处理函数 s.operation：先将对方场上可里侧化的怪兽全部变成里侧守备表示，若成功且对方场上仍有表侧表示卡，可选择将其全部送去墓地
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方怪兽区当前所有可以变成里侧表示的怪兽卡片组 g
	local g=Duel.GetMatchingGroup(Card.IsCanTurnSet,tp,0,LOCATION_MZONE,nil)
	-- 若卡片组 g 非空，则将这些怪兽全部变成里侧守备表示，并判断是否至少成功改变了1只怪兽的表示形式
	if g:GetCount()>0 and Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)>0 then
		-- 获取对方场上（怪兽区+魔陷区）所有表侧表示的卡组成的卡片组 g1
		local g1=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
		-- 若对方场上存在表侧表示卡，则询问操作玩家是否把这些表侧表示的卡全部送去墓地
		if g1:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否把对方场上的表侧表示的卡全部送去墓地？"
			-- 中断效果处理，使之后的送去墓地处理与前面的改变表示形式视为不同时发生（对应卡文“那之后”）
			Duel.BreakEffect()
			-- [脚本缺陷 YGO402] 将对方场上的表侧表示卡全部以效果原因（REASON_EFFECT）送去墓地。但注册 e1（以及共享此函数的 e2）时 SetCategory 仅包含 CATEGORY_POSITION+CATEGORY_MSET，漏写了 CATEGORY_TOGRAVE，会导致依赖效果分类检查（如部分抗性、AI 或插件判定）无法识别这两个效果包含送墓处理；正确写法应在 e1 与 e2 的 SetCategory 中补充 +CATEGORY_TOGRAVE。
			Duel.SendtoGrave(g1,REASON_EFFECT)
		end
	end
end
