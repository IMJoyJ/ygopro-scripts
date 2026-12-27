--デス・レジーナ・デーモン
-- 效果：
-- ←9 【灵摆】 9→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：以自己的墓地·除外状态的1张「恶魔」魔法·陷阱卡为对象才能发动。这张卡破坏，作为对象的卡加入手卡。
-- 【怪兽效果】
-- 「恶魔们的玉座」降临
-- 这张卡不用仪式召唤不能特殊召唤。这个卡名的①的怪兽效果1回合只能使用1次。
-- ①：这张卡仪式召唤的场合才能发动。对方场上的魔法·陷阱卡全部破坏。这张卡在额外怪兽区域存在的场合，可以再把对方墓地的魔法·陷阱卡全部除外。
-- ②：额外怪兽区域的这张卡不受其他怪兽的效果影响。
local s,id,o=GetID()
-- 初始化卡片效果：登记卡名关联「恶魔们的玉座」、苏生限制与灵摆属性，并注册仪式召唤限制e0、灵摆①效果e1（破坏自身并回收「恶魔」魔陷）、怪兽①效果e2（仪式召唤时破坏对方场上魔陷并可除外对方墓地魔陷）、怪兽②效果e3（额外怪兽区不受其他怪兽效果影响）。
function s.initial_effect(c)
	-- 记录卡名关联：声明此卡文本记载了仪式魔法「恶魔们的玉座」(63679166)。
	aux.AddCodeList(c,63679166)
	c:EnableReviveLimit()
	-- 为卡片启用灵摆怪兽属性（注册灵摆刻度发动与灵摆召唤规则）。
	aux.EnablePendulumAttribute(c)
	-- 这张卡不用仪式召唤不能特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	-- 设定特殊召唤条件校验函数为aux.ritlimit，仅允许通过仪式召唤方式特殊召唤。
	e0:SetValue(aux.ritlimit)
	c:RegisterEffect(e0)
	-- 这个卡名的灵摆效果1回合只能使用1次。①：以自己的墓地·除外状态的1张「恶魔」魔法·陷阱卡为对象才能发动。这张卡破坏，作为对象的卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"回收效果"
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_TOHAND)
	e1:SetRange(LOCATION_PZONE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- 这个卡名的①的怪兽效果1回合只能使用1次。①：这张卡仪式召唤的场合才能发动。对方场上的魔法·陷阱卡全部破坏。这张卡在额外怪兽区域存在的场合，可以再把对方墓地的魔法·陷阱卡全部除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"破坏效果"
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_REMOVE+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.descon)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	-- ②：额外怪兽区域的这张卡不受其他怪兽的效果影响。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetCondition(s.efcon)
	e3:SetValue(s.efilter)
	c:RegisterEffect(e3)
end
-- 灵摆①效果筛选函数：表侧表示（除外区表侧或墓地）、属于魔法或陷阱、卡名带有「恶魔」(0x45)字段且能够加入手卡的卡。
function s.thfilter(c)
	return c:IsFaceupEx() and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSetCard(0x45) and c:IsAbleToHand()
end
-- 灵摆①效果的取对象检查与设置函数：从自己墓地·除外状态选1张满足s.thfilter的卡作为对象，并设置破坏自身及对象回手卡的操作信息（注意第56行chkc校验漏写控制者限定，详见第11条）。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【轻微缺陷/YGO304】对象转移校验缺少chkc:IsControler(tp)，与卡文“自己的墓地·除外状态”及第57/59行单侧IsExistingTarget/SelectTarget（tp,LOCATION_GRAVE+LOCATION_REMOVED,0）不一致；虽当前OCG暂无非场上转对象卡故实战暂不会触发误判，但建议补上chkc:IsControler(tp)以作防御性修正。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and s.thfilter(chkc) end
	-- 检查自己的墓地和除外区是否存在至少1张满足s.thfilter且能成为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 向发动玩家显示提示信息：请选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动玩家从自己的墓地·除外区选择1张满足s.thfilter的卡作为效果对象。
	local g=Duel.SelectTarget(tp,s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	-- 设置连锁操作信息：预计破坏这张卡自身（e:GetHandler()）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
	-- 设置连锁操作信息：预计将选中的对象卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 灵摆①效果结算函数：确认自身仍与连锁相关并破坏自身后，若对象卡仍与连锁相关且不受王家长眠之谷影响，则将其加入手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象卡。
	local tc=Duel.GetFirstTarget()
	-- 确认这张卡仍与当前连锁相关联，并以效果破坏这张卡（实际破坏成功才继续）。
	if c:IsRelateToChain() and Duel.Destroy(c,REASON_EFFECT)~=0
		-- 确认对象卡仍与当前连锁相关联，且通过aux.NecroValleyFilter()(tc)的王家长眠之谷过滤检查。
		and tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) then
		-- 将对象卡加入持有者手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- 怪兽①效果发动条件：判断这张卡是否通过仪式召唤（SUMMON_TYPE_RITUAL）方式特殊召唤出场。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
-- 破坏目标筛选函数：判断卡片是否为魔法·陷阱卡。
function s.desfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 怪兽①效果发动检查函数：检查对方场上是否存在魔法·陷阱卡（排除自身），并设置全部破坏的操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查对方场上是否存在至少1张魔法·陷阱卡（排除自身）。
	if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_ONFIELD,1,c) end
	-- 获取对方场上当前所有的魔法·陷阱卡组成卡片组。
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_ONFIELD,c)
	-- 设置连锁操作信息：预计破坏对方场上获取到的全部魔法·陷阱卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- 除外筛选函数：判断卡片是否为魔法·陷阱卡且能够被除外。
function s.rmfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToRemove()
end
-- 怪兽①效果结算函数：破坏对方场上全部魔法·陷阱卡；若实际破坏了至少1张且自身仍在额外怪兽区，可再把对方墓地中不受王家长眠之谷影响的魔法·陷阱卡全部除外。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方场上所有的魔法·陷阱卡组成卡片组。
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果破坏对方场上所有魔法·陷阱卡，仅当实际破坏数量不为0时继续判断是否追加除外处理。
	if Duel.Destroy(sg,REASON_EFFECT)~=0
		and c:IsRelateToChain() and c:GetSequence()>4
		-- 检查对方墓地是否存在不受王家长眠之谷影响且可被除外的魔法·陷阱卡。
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.rmfilter),tp,0,LOCATION_GRAVE,1,nil)
		-- 询问发动玩家是否除外对方墓地的魔法·陷阱卡。
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否除外？"
		-- 中断效果处理，使破坏对方场上魔陷与接下来的除外对方墓地魔陷视为不同时处理。
		Duel.BreakEffect()
		-- 获取对方墓地中不受王家长眠之谷影响且可被除外的全部魔法·陷阱卡。
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.rmfilter),tp,0,LOCATION_GRAVE,nil)
		if g:GetCount()>0 then
			-- 将获取到的对方墓地魔法·陷阱卡全部表侧除外。
			Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
		end
	end
end
-- 怪兽②效果适用条件：判断这张卡所在的区域序号是否大于4（即位于额外怪兽区域）。
function s.efcon(e)
	return e:GetHandler():GetSequence()>4
end
-- 怪兽②效果免疫过滤：对来自其他怪兽（te:IsActiveType(TYPE_MONSTER)且Owner不同于自身Owner）的效果免疫。
function s.efilter(e,te)
	return te:IsActiveType(TYPE_MONSTER) and te:GetOwner()~=e:GetOwner()
end
