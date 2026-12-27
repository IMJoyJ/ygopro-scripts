--超重荒神スサノ－O
-- 效果：
-- 机械族调整＋调整以外的「超重武者」怪兽1只以上
-- 这张卡在规则上也当作「超重武者」卡使用。
-- ①：这张卡可以用表侧守备表示的状态作出攻击。那个场合，这张卡用守备力当作攻击力使用进行伤害计算。
-- ②：1回合1次，自己墓地没有魔法·陷阱卡存在的场合，以对方墓地1张魔法·陷阱卡为对象才能发动。那张卡在自己场上盖放。这个效果盖放的卡从场上离开的场合除外。这个效果在对方回合也能发动。
function c494922.initial_effect(c)
	-- 注册同调召唤手续：机械族调整＋调整以外的「超重武者」（0x9a）怪兽1只以上
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_MACHINE),aux.NonTuner(Card.IsSetCard,0x9a),1)
	c:EnableReviveLimit()
	-- ①：这张卡可以用表侧守备表示的状态作出攻击。那个场合，这张卡用守备力当作攻击力使用进行伤害计算。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DEFENSE_ATTACK)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- ②：1回合1次，自己墓地没有魔法·陷阱卡存在的场合，以对方墓地1张魔法·陷阱卡为对象才能发动。那张卡在自己场上盖放。这个效果盖放的卡从场上离开的场合除外。这个效果在对方回合也能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(494922,0))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCategory(CATEGORY_SSET)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCondition(c494922.setcon)
	e2:SetTarget(c494922.settg)
	e2:SetOperation(c494922.setop)
	c:RegisterEffect(e2)
end
-- 魔法·陷阱卡筛选函数：判断卡片c是否为魔法或陷阱卡
function c494922.filter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ②效果发动条件函数：检查自己墓地是否不存在任何魔法·陷阱卡
function c494922.setcon(e,tp,eg,ep,ev,re,r,rp)
	-- 校验自己墓地中是否不存在满足filter（魔法·陷阱卡）的卡片
	return not Duel.IsExistingMatchingCard(c494922.filter,tp,LOCATION_GRAVE,0,1,nil)
end
-- 盖放对象筛选函数：筛选魔法·陷阱卡且无视区域限制可盖放，同时若是场地魔法或自己魔陷区仍有空位则满足条件
function c494922.setfilter(c,tp)
	-- 检查c是否为魔陷、是否满足IsSSetable(true)，并且为场地魔法或自己魔陷区存在空位
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable(true) and (c:IsType(TYPE_FIELD) or Duel.GetLocationCount(tp,LOCATION_SZONE)>0)
end
-- ②效果对象检查与选择：确认对方墓地存在可盖放的魔法·陷阱卡，选择1张作为对象并登记CATEGORY_LEAVE_GRAVE操作信息
function c494922.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_GRAVE) and c494922.setfilter(chkc,tp) end
	-- 发动条件检查：确认对方墓地存在至少1张满足setfilter且可成为效果对象的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingTarget(c494922.setfilter,tp,0,LOCATION_GRAVE,1,nil,tp) end
	-- 向自己玩家发送提示消息：请选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家从对方墓地选择1张满足setfilter的魔法·陷阱卡作为连锁对象
	local g=Duel.SelectTarget(tp,c494922.setfilter,tp,0,LOCATION_GRAVE,1,1,nil,tp)
	-- 设置当前连锁的CATEGORY_LEAVE_GRAVE操作信息，目标为选中的对象卡g（数量1）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- ②效果处理函数：若对象卡仍与效果保持联系，则将其盖放到自己场上，并施加从场上离开时除外的单卡重定向效果
function c494922.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第一个对象卡
	local tc=Duel.GetFirstTarget()
	-- 判断对象卡是否仍与效果保持联系，并执行Duel.SSet将其盖放到自己场上且确认盖放成功（返回值不为0）
	if tc:IsRelateToEffect(e) and Duel.SSet(tp,tc)~=0 then
		-- 这个效果盖放的卡从场上离开的场合除外。（为盖放卡tc动态注册离场重定向至除外区的单卡效果）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷/YGO340】此处动态施加的EFFECT_LEAVE_FIELD_REDIRECT（配合RESETS_REDIRECT）缺少EFFECT_FLAG_CANNOT_DISABLE；若该卡在离场前被效果无效（例如表侧发动时被无效或作为陷阱怪兽被无效），ocgcore默认会过滤掉被无效的非CANNOT_DISABLE效果，导致该卡无法按卡文正确除外而是送去墓地。应补充e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		tc:RegisterEffect(e1,true)
	end
end
