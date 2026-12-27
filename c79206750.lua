--アビスコーン
-- 效果：
-- 选择自己场上1只名字带有「水精鳞」的怪兽才能发动。选择的怪兽的攻击力直到结束阶段时上升1000。此外，盖放的这张卡被送去墓地时，选择对方场上1只怪兽送去墓地。
function c79206750.initial_effect(c)
	-- 选择自己场上1只名字带有「水精鳞」的怪兽才能发动。选择的怪兽的攻击力直到结束阶段时上升1000。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 设置伤害步骤发动条件：使用aux.dscon限制只能在伤害步骤以外或伤害计算前发动。
	e1:SetCondition(aux.dscon)
	e1:SetTarget(c79206750.target)
	e1:SetOperation(c79206750.activate)
	c:RegisterEffect(e1)
	-- 此外，盖放的这张卡被送去墓地时，选择对方场上1只怪兽送去墓地。 [缺陷/YGO402：e2未调用SetCategory(CATEGORY_TOGRAVE)，虽在tgtg中设置了CATEGORY_TOGRAVE的OperationInfo，但效果自身缺少分类声明；应在e2注册时补写e2:SetCategory(CATEGORY_TOGRAVE)]
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(79206750,0))  --"怪兽送墓"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c79206750.tgcon)
	e2:SetTarget(c79206750.tgtg)
	e2:SetOperation(c79206750.tgop)
	c:RegisterEffect(e2)
end
-- 定义过滤函数：筛选表侧表示且卡名带有「水精鳞」（0x74）的怪兽。
function c79206750.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x74)
end
-- ①效果的目标处理函数：检查并选择自己场上1只满足条件的「水精鳞」表侧表示怪兽作为对象。
function c79206750.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c79206750.filter(chkc) end
	-- 发动条件检查：确认自己怪兽区至少存在1只可作为对象的表侧表示「水精鳞」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c79206750.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家发送选择提示信息：“请选择表侧表示的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家选择自己怪兽区1只表侧表示的「水精鳞」怪兽并将其设为当前连锁的对象。
	Duel.SelectTarget(tp,c79206750.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ①效果的处理函数：若对象怪兽仍与效果保持联系且为表侧表示，则赋予其攻击力上升1000的自身效果。
function c79206750.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的第一个（唯一的）对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 选择的怪兽的攻击力直到结束阶段时上升1000。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(1000)
		tc:RegisterEffect(e1)
	end
end
-- ②效果的发动条件函数：检查这张卡之前是否在场上且为里侧表示（盖放状态）。
function c79206750.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD) and e:GetHandler():IsPreviousPosition(POS_FACEDOWN)
end
-- ②效果的目标处理函数：由于是必发效果，chk==0直接返回true；发动时选取对方场上1只怪兽作为对象并设置送去墓地的操作信息。
function c79206750.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
	if chk==0 then return true end
	-- 向发动玩家发送选择提示信息：“请选择要送去墓地的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家选择对方怪兽区1只怪兽并将其设为当前连锁的对象。
	local g=Duel.SelectTarget(tp,nil,tp,0,LOCATION_MZONE,1,1,nil)
	-- 登记当前连锁的操作信息：预计将所选对象卡送去墓地（CATEGORY_TOGRAVE）。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,g:GetCount(),0,0)
end
-- ②效果的处理函数：若对象怪兽仍存在且与效果保持联系，则将其以效果原因送去墓地。
function c79206750.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的第一个（唯一的）对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 将对象怪兽以效果原因送去墓地。 [缺陷/YGO402：确认属真实脚本缺陷，所属效果e2漏写了e2:SetCategory(CATEGORY_TOGRAVE)。虽然tgtg内已调用SetOperationInfo登记了CATEGORY_TOGRAVE，但效果本体未声明CATEGORY_TOGRAVE会影响不依赖连锁OperationInfo的效果分类判定；正确思路是在initial_effect中为e2补上e2:SetCategory(CATEGORY_TOGRAVE)]
		Duel.SendtoGrave(tc,REASON_EFFECT)
	end
end
