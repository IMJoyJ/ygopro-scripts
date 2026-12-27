--転生炎獣ウルヴィー
-- 效果：
-- 这个卡名的②③的效果1回合只能有1次使用其中任意1个。
-- ①：这张卡为素材作连接召唤成功的怪兽在那个回合不会被战斗·效果破坏。
-- ②：这张卡从墓地的特殊召唤成功的场合，以自己墓地1只炎属性怪兽为对象才能发动。那只怪兽加入手卡。
-- ③：这张卡因效果从自己墓地加入手卡的场合，把这张卡给对方观看，以自己墓地1只炎属性怪兽为对象才能发动。那只怪兽加入手卡。
function c13173832.initial_effect(c)
	-- ①：这张卡为素材作连接召唤成功的怪兽在那个回合不会被战斗·效果破坏。（缺陷：lkop中rc:RegisterEffect缺少forced=true参数，面对效果免疫怪兽会静默失败）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_BE_MATERIAL)
	e1:SetProperty(EFFECT_FLAG_EVENT_PLAYER)
	e1:SetCondition(c13173832.lkcon)
	e1:SetOperation(c13173832.lkop)
	c:RegisterEffect(e1)
	-- ②：这张卡从墓地的特殊召唤成功的场合，以自己墓地1只炎属性怪兽为对象才能发动。那只怪兽加入手卡。（注：e3复用e2并通过同一CountLimit(1,13173832)实现②③每回合合计1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(13173832,0))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,13173832)
	e2:SetCondition(c13173832.thcon1)
	e2:SetTarget(c13173832.thtg)
	e2:SetOperation(c13173832.thop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetDescription(aux.Stringid(13173832,1))
	e3:SetCode(EVENT_TO_HAND)
	e3:SetCondition(c13173832.thcon2)
	e3:SetCost(c13173832.thcost)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件函数：判断这张卡是否是作为连接召唤素材（r==REASON_LINK）被使用。
function c13173832.lkcon(e,tp,eg,ep,ev,re,r,rp)
	return r==REASON_LINK
end
-- ①效果的处理函数：给以这张卡为素材连接召唤出来的怪兽rc赋予该回合不会被战斗·效果破坏的效果（缺陷：两次RegisterEffect均缺少第2参数true）。
function c13173832.lkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=c:GetReasonCard()
	-- 为连接召唤怪兽rc创建并注册该回合不会被战斗破坏的单卡效果（缺陷：缺少forced=true参数）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetValue(1)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	-- 【脚本缺陷/YGO337】向连接召唤怪兽rc注册EFFECT_INDESTRUCTABLE_BATTLE时缺少第2参数true（forced=true）。依据ocgcore机制，未传true时会检查rc对owner(狼獾)效果的免疫状态；面对全抗或不受其他怪兽效果影响的连接怪兽时，该抗性效果会被静默丢弃而不生效（本效果按官方裁定不属于怪兽发动/适用效果，即使狼獾自身无效也应适用），应改为rc:RegisterEffect(e1,true)。
	rc:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	-- 【脚本缺陷/YGO337】向连接召唤怪兽rc注册EFFECT_INDESTRUCTABLE_EFFECT时同样缺少第2参数true（forced=true）。面对全抗或效果免疫的连接怪兽时赋予的效果破坏抗性会被静默丢弃，应改为rc:RegisterEffect(e2,true)。
	rc:RegisterEffect(e2)
end
-- ②效果的条件函数：检查自身此前的位置是否为墓地（LOCATION_GRAVE）。
function c13173832.thcon1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_GRAVE)
end
-- ③效果的条件函数：检查自身是否因效果（REASON_EFFECT）从自己（tp）的墓地加入手卡。
function c13173832.thcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return bit.band(r,REASON_EFFECT)~=0 and c:IsPreviousLocation(LOCATION_GRAVE) and c:IsPreviousControler(tp)
end
-- ③效果的代价函数：发动前检查自身在手卡中未处于公开状态（用于满足“把这张卡给对方观看”的公开条件）。
function c13173832.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 过滤函数：筛选属性为炎（ATTRIBUTE_FIRE）且可以加入手卡的怪兽。
function c13173832.thfilter(c)
	return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsAbleToHand()
end
-- ②③共用的target函数：选取自己墓地1只炎属性怪兽作为对象并登记回手卡的操作信息。
function c13173832.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c13173832.thfilter(chkc) end
	-- 发动时检查自己墓地是否存在至少1只满足thfilter条件的炎属性怪兽可以作为对象。
	if chk==0 then return Duel.IsExistingTarget(c13173832.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向玩家提示“请选择要加入手牌的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家选择自己墓地1只满足thfilter条件的炎属性怪兽并设为效果对象。
	local g=Duel.SelectTarget(tp,c13173832.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 向引擎声明本次效果将对目标卡组g执行CATEGORY_TOHAND操作。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②③共用的处理函数：若对象怪兽仍与当前效果有关联，则将其加入手卡。
function c13173832.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第一个对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果（REASON_EFFECT）将目标怪兽tc加入其持有者的手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
