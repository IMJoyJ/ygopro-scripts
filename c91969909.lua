--女神ウルドの裁断
-- 效果：
-- ①：自己场上的「女武神」怪兽不会成为对方的效果的对象，不会被对方的效果破坏。
-- ②：1回合1次，宣言1个卡名，以对方场上盖放的1张卡为对象才能发动。那张盖放的卡给双方确认，宣言的卡的场合，那张卡除外。不是的场合，选自己场上1张卡除外。
function c91969909.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己场上的「女武神」怪兽不会被对方的效果破坏。（注：第36行indesval存在YGO104边界判定缺陷，详见id 6）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	-- 将①效果的抗效果破坏范围限定为自己场上卡名含有「女武神」（0x122）的怪兽。
	e2:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x122))
	e2:SetValue(c91969909.indesval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	-- 使用aux.tgoval限定仅自己玩家能将其选为效果对象，实现「不会成为对方的效果的对象」。
	e3:SetValue(aux.tgoval)
	c:RegisterEffect(e3)
	-- ②：1回合1次，宣言1个卡名，以对方场上盖放的1张卡为对象才能发动。那张盖放的卡给双方确认，宣言的卡的场合，那张卡除外。不是的场合，选自己场上1张卡除外。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_REMOVE)
	e4:SetDescription(aux.Stringid(91969909,0))
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetCountLimit(1)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_SZONE)
	e4:SetTarget(c91969909.rmtg)
	e4:SetOperation(c91969909.rmop)
	c:RegisterEffect(e4)
end
-- 判断尝试破坏的来源玩家是否为对方（注：第36行使用~=存在YGO104边界缺陷）。
function c91969909.indesval(e,re,rp)
	-- 【真实缺陷/YGO104（边界判定）】判定对方操作使用了rp~=e:GetHandlerPlayer()，当rp为PLAYER_NONE(2)时（例如ocgcore/libcard.cpp:2185的Card.IsDestructable(e)在非连锁检查上下文传入core.reason_player，或libduel.cpp:212缺省沿用时）也会返回true，从而将无明确归属玩家的破坏误判为对方效果破坏。应改为return rp==1-e:GetHandlerPlayer()。
	return rp~=e:GetHandlerPlayer()
end
-- 过滤条件：筛选里侧表示且可以被除外的卡。
function c91969909.rmfilter(c)
	return c:IsFacedown() and c:IsAbleToRemove()
end
-- ②效果的发动合法性检查、选取对象盖放卡、宣言1个卡名并记录宣言参数。
function c91969909.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and c91969909.rmfilter(chkc) end
	-- 检查对方场上是否存在至少1张里侧表示且能成为对象并被除外的卡。
	if chk==0 then return Duel.IsExistingTarget(c91969909.rmfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向发动方提示选择里侧表示的卡作为对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEDOWN)  --"请选择里侧表示的卡"
	-- 让发动方从对方场上选择1张里侧表示且可除外的卡作为连锁对象。
	local g=Duel.SelectTarget(tp,c91969909.rmfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 向发动方提示宣言1个卡名。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)  --"请宣言一个卡名"
	-- 让发动方宣言1个卡名并返回其对应的卡号。
	local ac=Duel.AnnounceCard(tp)
	-- 将宣言的卡号保存为当前连锁的对象参数，供效果处理阶段读取比对。
	Duel.SetTargetParam(ac)
	-- 声明本次连锁包含宣言卡名操作（CATEGORY_ANNOUNCE）。
	Duel.SetOperationInfo(0,CATEGORY_ANNOUNCE,nil,0,tp,0)
end
-- ②效果处理：确认自身与对象均仍与效果关联且对象仍为里侧表示（符合官方裁定），展示对象卡后若与宣言卡名一致则将其除外，否则选自己场上1张卡除外。
function c91969909.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 读取发动时记录在连锁参数中的宣言卡号。
	local ac=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	-- 获取发动时选取的对方场上里侧盖放卡对象。
	local tc=Duel.GetFirstTarget()
	if not (e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFacedown()) then return end
	-- 向发动方tp展示对象盖放卡；因该卡原本由对方控制，对方本就可查看己方盖放卡，故效果上等价于给双方确认。
	Duel.ConfirmCards(tp,tc)
	if tc:IsCode(ac) then
		-- 若对象卡的卡名与宣言一致，将该卡表侧表示除外。
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	else
		-- 若对象卡不是宣言的卡，向发动方提示选择要除外的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让发动方从自己场上选择1张可除外的卡（不取对象）。
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_ONFIELD,0,1,1,nil)
		if #g>0 then
			-- 将选中的自己场上的卡表侧表示除外。
			Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
		end
	end
end
