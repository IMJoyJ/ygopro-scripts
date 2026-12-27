--Ms.JUDGE
-- 效果：
-- 「审判女士」的效果1回合只能使用1次。
-- ①：只要这张卡在怪兽区域存在，对方的卡的效果发动的场合，那次处理进行时进行2次投掷硬币，2次都是表的场合，那个效果无效。
function c86767655.initial_effect(c)
	-- ①：只要这张卡在怪兽区域存在，对方的卡的效果发动的场合（在对方连锁发动时注册标记以记录这张卡当时在场且未受无效影响）。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EVENT_CHAINING)
	e0:SetRange(LOCATION_MZONE)
	-- 使用aux.chainreg在连锁发动时给自身添加FLAG_ID_CHAINING标记，用于确认效果处理时这张卡在对应连锁发动时已在场上存在。
	e0:SetOperation(aux.chainreg)
	c:RegisterEffect(e0)
	-- 「审判女士」的效果1回合只能使用1次。①：只要这张卡在怪兽区域存在，对方的卡的效果发动的场合，那次处理进行时进行2次投掷硬币，2次都是表的场合，那个效果无效。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	-- 设置CATEGORY_COIN分类。【静态分析提示/YGO402(Info)】e1为不入连锁的EFFECT_TYPE_CONTINUOUS效果，SetCategory通常仅用于入连锁效果的分类检测；虽ocgcore源码effect.h中category_checklist会将CATEGORY_COIN映射到EFFECT_FLAG_COIN，但在连续效果上仍属非必要的冗余标注，移除不影响常规结算。
	e1:SetCategory(CATEGORY_COIN)
	e1:SetCode(EVENT_CHAIN_SOLVING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,86767655)
	e1:SetCondition(c86767655.discon)
	e1:SetOperation(c86767655.disop)
	c:RegisterEffect(e1)
end
-- ②处理条件：判断本次处理的连锁是否由对方发动（rp==1-tp），且自身带有FLAG_ID_CHAINING标记（即对方发动时本卡已在怪兽区存在）。
function c86767655.discon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and e:GetHandler():GetFlagEffect(FLAG_ID_CHAINING)>0
end
-- 连续效果处理：提示发动了审判女士的效果，进行2次投掷硬币，若2次都是正面（结果之和为2）则使当前处理的对方连锁效果无效。
function c86767655.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 向双方提示显示卡片86767655（审判女士）的效果适用动画（不入连锁）。
	Duel.Hint(HINT_CARD,0,86767655)
	-- 由控制者tp投掷2次硬币，结果存入c1、c2（1为正面，0为反面）。
	local c1,c2=Duel.TossCoin(tp,2)
	if c1+c2==2 then
		-- 若2次投掷均为正面，则使正在处理的连锁ev的效果无效。
		Duel.NegateEffect(ev)
	end
end
