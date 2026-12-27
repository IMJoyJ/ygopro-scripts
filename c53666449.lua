--天空賢者ミネルヴァ
-- 效果：
-- ①：只要这张卡在怪兽区域存在，每次自己或者对方把反击陷阱卡发动，这张卡的攻击力上升500，场上有「天空的圣域」存在的场合，再从自己墓地选和那张发动的反击陷阱卡卡名不同的1张反击陷阱卡加入手卡。
function c53666449.initial_effect(c)
	-- 记录这张卡的卡文记载了「天空的圣域」(56433456)的卡名
	aux.AddCodeList(c,56433456)
	-- ①：只要这张卡在怪兽区域存在，每次自己或者对方把反击陷阱卡发动（用于配合e1记录连锁发生时此卡是否在场上）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EVENT_CHAINING)
	e0:SetRange(LOCATION_MZONE)
	-- 调用aux.chainreg，在连锁发动时给自身注册临时标识，用于确认效果处理结束时此卡在发动瞬间已在怪兽区表侧存在
	e0:SetOperation(aux.chainreg)
	c:RegisterEffect(e0)
	-- ①：只要这张卡在怪兽区域存在，每次自己或者对方把反击陷阱卡发动，这张卡的攻击力上升500，场上有「天空的圣域」存在的场合，再从自己墓地选和那张发动的反击陷阱卡卡名不同的1张反击陷阱卡加入手卡。
	local e1=Effect.CreateEffect(c)
	-- 【静态分析属实/Info】e1是EFFECT_TYPE_CONTINUOUS不入连锁效果，SetCategory仅用于入连锁效果（供连锁检测与分类判定使用），此处设置CATEGORY_ATKCHANGE+CATEGORY_TOHAND属于冗余写法，可删除该行
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_SOLVED)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c53666449.atkcon)
	e1:SetOperation(c53666449.atkop)
	c:RegisterEffect(e1)
end
-- 触发条件：引发连锁的是魔法·陷阱卡的发动（EFFECT_TYPE_ACTIVATE）且属于反击陷阱，同时自身在连锁发动时已带有FLAG_ID_CHAINING标识
function c53666449.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_COUNTER) and e:GetHandler():GetFlagEffect(FLAG_ID_CHAINING)>0
end
-- 过滤函数：筛选卡类型为反击陷阱、卡名与传入的发动卡卡名不同，且能加入手卡的卡片
function c53666449.thfilter(c,code)
	return c:IsType(TYPE_COUNTER) and not c:IsCode(code) and c:IsAbleToHand()
end
-- 效果处理：先给自身施加攻击力上升500的永续变化，再检查场上有「天空的圣域」且墓地有符合条件的反击陷阱时，选1张加入手卡
function c53666449.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这张卡的攻击力上升500，
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(500)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	c:RegisterEffect(e1)
	local rc=re:GetHandler()
	-- 从自己墓地获取符合thfilter条件且不受「王家长眠之谷」限制的卡片组（排除与刚刚发动的反击陷阱卡同名的卡）
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c53666449.thfilter),tp,LOCATION_GRAVE,0,nil,rc:GetCode())
	-- 判断场上是否存在生效中的「天空的圣域」(56433456)，且墓地中存在至少1张可回收的反击陷阱卡
	if Duel.IsEnvironment(56433456) and g:GetCount()>0 then
		-- 向双方提示「天空贤者 密涅瓦」(53666449)的后续回收效果适用
		Duel.Hint(HINT_CARD,0,53666449)
		-- 向自己发送选择提示：请选择要加入手牌的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将选出的1张反击陷阱卡以效果原因加入持有者手卡
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
	end
end
