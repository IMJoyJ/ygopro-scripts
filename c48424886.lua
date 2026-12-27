--エルシャドール・エグリスタ
-- 效果：
-- 「影依」怪兽＋炎属性怪兽
-- 这张卡用融合召唤才能从额外卡组特殊召唤。这个卡名的①的效果1回合只能使用1次。
-- ①：对方把怪兽特殊召唤之际才能发动。那次特殊召唤无效，那些怪兽破坏。那之后，从自己手卡选1张「影依」卡送去墓地。
-- ②：这张卡被送去墓地的场合，以自己墓地1张「影依」魔法·陷阱卡为对象才能发动。那张卡加入手卡。
function c48424886.initial_effect(c)
	c:EnableReviveLimit()
	-- 「影依」怪兽＋炎属性怪兽（融合素材指定函数，要求1只「影依」怪兽和1只炎属性怪兽）
	aux.AddFusionProcShaddoll(c,ATTRIBUTE_FIRE)
	-- 这张卡用融合召唤才能从额外卡组特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EFFECT_SPSUMMON_CONDITION)
	e2:SetRange(LOCATION_EXTRA)
	e2:SetValue(c48424886.splimit)
	c:RegisterEffect(e2)
	-- 这个卡名的①的效果1回合只能使用1次。①：对方把怪兽特殊召唤之际才能发动。那次特殊召唤无效，那些怪兽破坏。那之后，从自己手卡选1张「影依」卡送去墓地。（注：e3漏标CATEGORY_TOGRAVE且target未设置对应OperationInfo，详见第59行诊断）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(48424886,0))  --"无效并破坏"
	e3:SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EVENT_SPSUMMON)
	e3:SetCountLimit(1,48424886)
	e3:SetCondition(c48424886.condition)
	e3:SetTarget(c48424886.target)
	e3:SetOperation(c48424886.operation)
	c:RegisterEffect(e3)
	-- ②：这张卡被送去墓地的场合，以自己墓地1张「影依」魔法·陷阱卡为对象才能发动。那张卡加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(48424886,1))  --"卡片回收"
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e4:SetTarget(c48424886.thtg)
	e4:SetOperation(c48424886.thop)
	c:RegisterEffect(e4)
end
-- 特殊召唤限制函数：仅允许以融合召唤方式特殊召唤
function c48424886.splimit(e,se,sp,st)
	return bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
end
-- ①效果的发动条件函数：仅在对方特殊召唤怪兽之际且当前不处于连锁处理中时满足
function c48424886.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断发动特殊召唤的玩家是否为对方（tp~=ep），且当前连锁数为0（仅能对应不入连锁的特殊召唤）
	return tp~=ep and Duel.GetCurrentChain()==0
end
-- 手卡送墓过滤器：判断卡片是否属于「影依」（0x9d）字段
function c48424886.filter(c)
	return c:IsSetCard(0x9d)
end
-- ①效果的对象与发动条件检查函数：确认自己手卡有「影依」卡，并登记无效特殊召唤与破坏的操作信息（漏登记CATEGORY_TOGRAVE）
function c48424886.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1张「影依」卡
	if chk==0 then return Duel.IsExistingMatchingCard(c48424886.filter,tp,LOCATION_HAND,0,1,nil) end
	-- 设置操作信息：无效eg中所有正在特殊召唤的怪兽的召唤
	Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,eg:GetCount(),0,0)
	-- 设置操作信息：破坏eg中所有正在特殊召唤的怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,eg:GetCount(),0,0)
end
-- ①效果的效果处理函数：无效对方的特殊召唤并破坏对应怪兽，之后从自己手卡选1张「影依」卡送去墓地
function c48424886.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 使eg中对方的特殊召唤无效
	Duel.NegateSummon(eg)
	-- 以效果破坏eg中的怪兽
	Duel.Destroy(eg,REASON_EFFECT)
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己手卡选择1张「影依」卡
	local g=Duel.SelectMatchingCard(tp,c48424886.filter,tp,LOCATION_HAND,0,1,1,nil)
	if g:GetCount()>0 then
		-- 中断效果处理，使「破坏」与「送去墓地」视为不同时处理
		Duel.BreakEffect()
		-- 【真实缺陷 / YGO402】发动型效果 `e3` 的 Operation 明确执行了 `Duel.SendtoGrave(g,REASON_EFFECT)`（对应卡文「那之后，从自己手卡选1张「影依」卡送去墓地」，且 target 阶段也校验了手卡存在影依卡），但 `e3:SetCategory` 仅写了 `CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY`，漏标 `CATEGORY_TOGRAVE`（target 中也缺少 `Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)`）。影响：依赖分类或操作信息判定送墓效果的相关卡/脚本可能无法正确识别此效果。正确思路：在 `e3:SetCategory` 中补充 `+CATEGORY_TOGRAVE`，并在 `target` 中补齐对应 `SetOperationInfo`
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
-- ②效果的回收过滤器：筛选自己墓地中属于「影依」（0x9d）字段的魔法·陷阱卡且可加入手卡
function c48424886.thfilter(c)
	return c:IsSetCard(0x9d) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- ②效果的对象处理函数：校验转对象时的chkc合法性、确认自己墓地存在符合条件的「影依」魔陷并选1张作为对象
function c48424886.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c48424886.thfilter(chkc) end
	-- 检查自己墓地是否存在至少1张可加入手卡的「影依」魔法·陷阱卡
	if chk==0 then return Duel.IsExistingTarget(c48424886.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1张「影依」魔法·陷阱卡作为对象
	local g=Duel.SelectTarget(tp,c48424886.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置操作信息：将对象卡g加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果的效果处理函数：确认对象仍与效果关联后将其加入自己手卡
function c48424886.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象卡以效果加入其持有者的手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
