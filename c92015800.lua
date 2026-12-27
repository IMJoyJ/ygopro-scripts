--No.76 諧調光師グラディエール
-- 效果：
-- 7星怪兽×2
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：这张卡的属性也当作这张卡作为超量素材中的怪兽的各自属性使用。
-- ②：这张卡不会被和持有和这张卡相同属性的怪兽的战斗破坏，不会被持有和这张卡相同属性的对方怪兽发动的效果破坏。
-- ③：以对方墓地1只怪兽为对象才能发动。这张卡1个超量素材取除，把作为对象的怪兽在这张卡下面重叠作为超量素材。这个效果在对方回合也能发动。
function c92015800.initial_effect(c)
	-- 7星怪兽×2：为这张卡注册使用2只7星怪兽进行超量召唤的手续。
	aux.AddXyzProcedure(c,nil,7,2)
	c:EnableReviveLimit()
	-- ①：这张卡的属性也当作这张卡作为超量素材中的怪兽的各自属性使用。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_ADD_ATTRIBUTE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetValue(c92015800.attval)
	c:RegisterEffect(e1)
	-- ②：这张卡不会被和持有和这张卡相同属性的怪兽的战斗破坏，
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetValue(c92015800.indval1)
	c:RegisterEffect(e2)
	-- 不会被持有和这张卡相同属性的对方怪兽发动的效果破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e3:SetValue(c92015800.indval2)
	c:RegisterEffect(e3)
	-- 这个卡名的③的效果1回合只能使用1次。③：自己·对方回合，以对方墓地1只怪兽为对象才能发动。这张卡1个超量素材取除，把作为对象的怪兽作为这张卡的超量素材。（注：第86行存在LUA108严重逻辑Bug，详见id 19）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(92015800,0))
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetCountLimit(1,92015800)
	e4:SetHintTiming(0,TIMING_END_PHASE)
	e4:SetTarget(c92015800.xyztg)
	e4:SetOperation(c92015800.xyzop)
	c:RegisterEffect(e4)
end
-- 在aux.xyz_number表中登记该超量怪兽的「No.」编号为76。
aux.xyz_number[92015800]=76
-- 过滤条件：筛选属于怪兽卡类型的超量素材。
function c92015800.effilter(c)
	return c:IsType(TYPE_MONSTER)
end
-- 遍历自身所有怪兽超量素材的属性并用按位或合并，动态返回要追加给自身的属性集合。
function c92015800.attval(e,c)
	local c=e:GetHandler()
	local og=c:GetOverlayGroup()
	local wg=og:Filter(c92015800.effilter,nil)
	local wbc=wg:GetFirst()
	local att=0
	while wbc do
		att=att|wbc:GetAttribute()
		wbc=wg:GetNext()
	end
	return att
end
-- 判断战斗对象怪兽是否与自身拥有相同属性（按位与结果非0时不会被战斗破坏）。
function c92015800.indval1(e,c)
	return c:GetBattleTarget():GetAttribute()&c:GetAttribute()~=0
end
-- 判断是否为对方发动的怪兽效果：若效果源怪兽与该效果关联且控制者未变（非里侧在怪兽区）则比对其当前属性，否则比对其原本属性是否与自身属性重合。
function c92015800.indval2(e,re,rp)
	if not (rp==1-e:GetHandlerPlayer() and re:IsActivated() and re:IsActiveType(TYPE_MONSTER)) then return false end
	local rc=re:GetHandler()
	if rc:IsRelateToEffect(re) and rc:IsControler(rp) and (rc:IsFaceup() or not rc:IsLocation(LOCATION_MZONE)) then
		return e:GetHandler():IsAttribute(rc:GetAttribute())
	else
		return e:GetHandler():IsAttribute(rc:GetOriginalAttribute())
	end
end
-- 过滤条件：筛选属于怪兽且能够作为超量素材的卡。
function c92015800.xyzfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsCanOverlay()
end
-- ③效果发动合法性检查：确认对方墓地存在可作超量素材的怪兽，且这张卡能够以效果取除1个超量素材。
function c92015800.xyztg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_GRAVE) and c92015800.xyzfilter(chkc) end
	-- 检查对方墓地是否存在至少1只可作为对象并成为超量素材的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c92015800.xyzfilter,tp,0,LOCATION_GRAVE,1,nil)
		and e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_EFFECT) end
	-- 向发动方提示选择要作为超量素材的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 让发动方从对方墓地选择1只满足条件的怪兽作为连锁对象。
	local g=Duel.SelectTarget(tp,c92015800.xyzfilter,tp,0,LOCATION_GRAVE,1,1,nil)
	-- 声明本效果涉及让对象怪兽离开墓地（CATEGORY_LEAVE_GRAVE）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- ③效果处理：取除这张卡1个超量素材后，把对象怪兽重叠为这张卡的超量素材（注：第86行RemoveOverlayCard缺少~=0比较，存在严重Bug）。
function c92015800.xyzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选取的对方墓地怪兽对象。
	local tc=Duel.GetFirstTarget()
	-- 【真实缺陷/LUA108（严重逻辑Bug）】依据ocgcore/libcard.cpp:1616与operations.cpp:804-806，Card.RemoveOverlayCard返回整数（实际取除的超量素材数量），素材不足或取除失败时返回0。Lua中数字0为真值，未补充~=0（或>0）会导致取除失败时该分支依然成立，违背官方裁定（「取り除くことに成功した場合、対象のモンスターをX素材にする」），在连锁中素材被提前取除等场合仍会错误地把对方墓地怪兽重叠为超量素材。应改为c:RemoveOverlayCard(tp,1,1,REASON_EFFECT)~=0。
	if c:IsRelateToEffect(e) and c:RemoveOverlayCard(tp,1,1,REASON_EFFECT) and tc:IsRelateToEffect(e) and tc:IsCanOverlay() then
		-- 将对方墓地的对象怪兽重叠在这张卡下面作为超量素材。
		Duel.Overlay(c,Group.FromCards(tc))
	end
end
