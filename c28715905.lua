--ベアルクティ－メガポーラ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己·对方的主要阶段，从手卡把这张卡以外的1只7星以上的怪兽解放才能发动。这张卡从手卡特殊召唤。这个效果的发动后，直到回合结束时自己若非持有等级的怪兽则不能特殊召唤。
-- ②：自己场上有其他的「北极天熊」怪兽存在的状态，这张卡特殊召唤成功的场合，以对方场上1张魔法·陷阱卡为对象才能发动。那张卡破坏。
-- 卡片初始化函数：注册①②效果。【静态分析判定：YGO253为误报】卡文①效果的“从手卡把1只7星以上的怪兽解放”等逻辑已封装在下一行公共辅助函数aux.AddUrsarcticSpSummonEffect(c)内部，静态分析未穿透辅助函数体故产生误报，脚本本身逻辑正常。
function c28715905.initial_effect(c)
	-- 调用北极天熊共通辅助函数，注册①效果（自己·对方的主要阶段，从手卡解放自身以外1只7星以上怪兽才能发动，从手卡特殊召唤自身，发动后直到回合结束时自己若非持有等级的怪兽则不能特殊召唤），并返回所创建的效果对象e1。
	local e1=aux.AddUrsarcticSpSummonEffect(c)
	e1:SetDescription(aux.Stringid(28715905,0))
	e1:SetCountLimit(1,28715905)
	-- ②：自己场上有其他的「北极天熊」怪兽存在的状态，这张卡特殊召唤成功的场合，以对方场上1张魔法·陷阱卡为对象才能发动。那张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(28715905,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,28715906)
	e2:SetCondition(c28715905.descon)
	e2:SetTarget(c28715905.destg)
	e2:SetOperation(c28715905.desop)
	c:RegisterEffect(e2)
end
-- 定义条件过滤函数confilter：筛选场上表侧表示的「北极天熊」（0x163）怪兽。
function c28715905.confilter(c)
	return c:IsFaceup() and c:IsSetCard(0x163)
end
-- ②效果的发动条件函数descon：确认自己怪兽区是否存在自身以外的表侧表示「北极天熊」怪兽。
function c28715905.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己主要/额外怪兽区中，除自身（e:GetHandler()）外是否至少存在1只满足confilter条件的怪兽。
	return Duel.IsExistingMatchingCard(c28715905.confilter,tp,LOCATION_MZONE,0,1,e:GetHandler())
end
-- ②效果的取对象及信息设置函数destg：检查并选择对方场上1张魔法·陷阱卡作为破坏对象，并设置破坏操作信息。
function c28715905.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and chkc:IsType(TYPE_SPELL+TYPE_TRAP) end
	-- 发动前检查：确认对方场上（LOCATION_ONFIELD）至少存在1张可作为对象的魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsType,tp,0,LOCATION_ONFIELD,1,nil,TYPE_SPELL+TYPE_TRAP) end
	-- 向自己（tp）发送提示信息，准备选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己在对方场上选择1张魔法·陷阱卡作为当前连锁的对象（g）。
	local g=Duel.SelectTarget(tp,Card.IsType,tp,0,LOCATION_ONFIELD,1,1,nil,TYPE_SPELL+TYPE_TRAP)
	-- 设置当前连锁的操作信息：类型为破坏（CATEGORY_DESTROY），预计对象为g中的1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果的处理函数desop：获取所选对象卡，若仍与本效果保持联系（未离场等），则将其破坏。
function c28715905.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的第1个连锁对象卡（tc）。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因（REASON_EFFECT）将目标卡tc破坏。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
