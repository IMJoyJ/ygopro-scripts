--魔界劇団－ビッグ・スター
-- 效果：
-- ←3 【灵摆】 3→
-- ①：1回合1次，把自己场上1只「魔界剧团」怪兽解放，以自己墓地1张「魔界台本」魔法卡为对象才能发动。那张卡加入手卡。
-- 【怪兽效果】
-- ①：在这张卡的召唤·特殊召唤成功时对方不能把魔法·陷阱卡的效果发动。
-- ②：1回合1次，自己主要阶段才能发动。从卡组选1张「魔界台本」魔法卡在自己场上盖放。这个效果盖放的卡在结束阶段送去墓地。
function c25629622.initial_effect(c)
	-- 为灵摆怪兽添加灵摆属性（灵摆召唤及灵摆卡的发动）
	aux.EnablePendulumAttribute(c)
	-- ①：1回合1次，把自己场上1只「魔界剧团」怪兽解放，以自己墓地1张「魔界台本」魔法卡为对象才能发动。那张卡加入手卡。（脚本瑕疵[YGO402]：e1未调用SetCategory(CATEGORY_TOHAND)，仅在thtg中设置了OperationInfo，应补上e1:SetCategory(CATEGORY_TOHAND)）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(25629622,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c25629622.thcost)
	e1:SetTarget(c25629622.thtg)
	e1:SetOperation(c25629622.thop)
	c:RegisterEffect(e1)
	-- ①：在这张卡的召唤·特殊召唤成功时对方不能把魔法·陷阱卡的效果发动。（召唤·特殊召唤成功时注册连锁限制或打标）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetOperation(c25629622.limop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- ①：在这张卡的召唤·特殊召唤成功时对方不能把魔法·陷阱卡的效果发动。（在当前连锁串结束时若带标则施加至连锁结束的魔陷发动限制）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e0:SetRange(LOCATION_MZONE)
	e0:SetCode(EVENT_CHAIN_END)
	e0:SetOperation(c25629622.limop2)
	c:RegisterEffect(e0)
	-- ②：1回合1次，自己主要阶段才能发动。从卡组选1张「魔界台本」魔法卡在自己场上盖放。这个效果盖放的卡在结束阶段送去墓地。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_SSET)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetTarget(c25629622.settg)
	e4:SetOperation(c25629622.setop)
	c:RegisterEffect(e4)
end
-- 定义灵摆①效果的代价函数：解放自己场上1只「魔界剧团」怪兽
function c25629622.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己场上存在至少1只「魔界剧团」怪兽可供解放
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsSetCard,1,nil,0x10ec) end
	-- 让玩家选择自己场上1只「魔界剧团」怪兽作为解放代价
	local g=Duel.SelectReleaseGroup(tp,Card.IsSetCard,1,1,nil,0x10ec)
	-- 将选中的怪兽作为代价解放
	Duel.Release(g,REASON_COST)
end
-- 定义回收目标的过滤函数：属于「魔界台本」字段的魔法卡且可加入手卡
function c25629622.thfilter(c)
	return c:IsSetCard(0x20ec) and c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end
-- 定义灵摆①效果的对象选择与操作信息设置函数
function c25629622.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c25629622.thfilter(chkc) end
	-- 发动检查：确认自己墓地存在至少1张符合条件的「魔界台本」魔法卡可成为对象
	if chk==0 then return Duel.IsExistingTarget(c25629622.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地选择1张符合条件的「魔界台本」魔法卡作为效果对象
	local g=Duel.SelectTarget(tp,c25629622.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记操作信息：将该对象加入手卡（注意e1本身仍缺少SetCategory(CATEGORY_TOHAND)）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 定义灵摆①效果的处理函数：将对象加入手卡
function c25629622.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 若对象卡仍与本效果保持联系则将其加入持有者手卡（真实瑕疵[YGO402]：所属发动型效果e1未设置SetCategory(CATEGORY_TOHAND)，依赖Effect.IsHasCategory的判定在发动前无法识别该效果含回手分类，应在e1初始化处补充e1:SetCategory(CATEGORY_TOHAND)）
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- 定义召唤·特殊召唤成功时的连锁限制注册处理函数
function c25629622.limop(e,tp,eg,ep,ev,re,r,rp)
	-- 若当前不在连锁中（召唤成功时未形成连锁）
	if Duel.GetCurrentChain()==0 then
		-- 设置连锁限制直至当前连锁串结束（对方不能发动魔法·陷阱卡的效果）
		Duel.SetChainLimitTillChainEnd(c25629622.chlimit)
	-- 若当前正处于连锁1处理中（例如由连锁1的特殊召唤效果出场）
	elseif Duel.GetCurrentChain()==1 then
		e:GetHandler():RegisterFlagEffect(25629622,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
-- 定义连锁限制函数：仅己方玩家或怪兽效果可以连锁发动（限制对方发动魔陷）
function c25629622.chlimit(e,rp,tp)
	return tp==rp or e:IsActiveType(TYPE_MONSTER)
end
-- 定义连锁串结束时补加连锁限制的处理函数
function c25629622.limop2(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():GetFlagEffect(25629622)~=0 then
		-- 若自身带有之前记录的标记，则设置连锁限制直至连锁结束并清除标记
		Duel.SetChainLimitTillChainEnd(c25629622.chlimit)
	end
	e:GetHandler():ResetFlagEffect(25629622)
end
-- 定义盖放目标的过滤函数：属于「魔界台本」字段、是魔法卡且可以盖放
function c25629622.setfilter(c)
	return c:IsSetCard(0x20ec) and c:IsType(TYPE_SPELL) and c:IsSSetable()
end
-- 定义怪兽②效果的对象检查函数
function c25629622.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己卡组存在至少1张可盖放的「魔界台本」魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c25629622.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
-- 定义怪兽②效果的处理函数：从卡组盖放1张「魔界台本」魔法卡并预约结束阶段送墓
function c25629622.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 从自己卡组选择1张符合条件的「魔界台本」魔法卡
	local g=Duel.SelectMatchingCard(tp,c25629622.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	-- 若选中了卡片且成功盖放到自己场上
	if tc and Duel.SSet(tp,tc)~=0 then
		local c=e:GetHandler()
		local fid=c:GetFieldID()
		tc:RegisterFlagEffect(25629622,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		-- 这个效果盖放的卡在结束阶段送去墓地。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetCountLimit(1)
		e1:SetLabel(fid)
		e1:SetLabelObject(tc)
		e1:SetCondition(c25629622.tgcon)
		e1:SetOperation(c25629622.tgop)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 为自己注册在结束阶段触发的不入连锁连续效果
		Duel.RegisterEffect(e1,tp)
	end
end
-- 定义结束阶段送墓的条件函数：检查该卡是否仍带有与场ID匹配的标记（未离场重置）
function c25629622.tgcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	return tc:GetFlagEffectLabel(25629622)==e:GetLabel()
end
-- 定义结束阶段送墓的处理函数：将记录的卡片送去墓地
function c25629622.tgop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 将该盖放的卡以效果原因送去墓地
	Duel.SendtoGrave(tc,REASON_EFFECT)
end
