--大いなる魔導
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己场上1只「大贤者」怪兽为对象才能发动。从自己的额外卡组·场上·墓地选1只4星以外的「大贤者」怪兽当作装备卡使用给作为对象的怪兽装备。自己墓地有「大贤者」融合·同调·超量·连接怪兽各1只以上存在的场合，也能从「大贤者」怪兽以外的额外卡组的融合·同调·超量·连接怪兽中选这个效果装备的怪兽。
function c7548747.initial_effect(c)
	-- ①：以自己场上1只「大贤者」怪兽为对象才能发动。从自己的额外卡组·场上·墓地选1只4星以外的「大贤者」怪兽当作装备卡使用给作为对象的怪兽装备。自己墓地有「大贤者」融合·同调·超量·连接怪兽各1只以上存在的场合，也能从「大贤者」怪兽以外的额外卡组的融合·同调·超量·连接怪兽中选这个效果装备的怪兽。（这个卡名的卡在1回合只能发动1张）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,7548747+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c7548747.target)
	e1:SetOperation(c7548747.activate)
	c:RegisterEffect(e1)
end
-- 取对象怪兽过滤函数：检查自己场上的表侧表示「大贤者」怪兽，且除其自身外存在可装备的候选怪兽。
function c7548747.filter(c,tp,check)
	-- 确认怪兽为表侧表示且字段为「大贤者」(0x150)，并且自己额外卡组·怪兽区·墓地中至少存在1只除该怪兽外符合 eqfilter 的卡。
	return c:IsFaceup() and c:IsSetCard(0x150) and Duel.IsExistingMatchingCard(c7548747.eqfilter,tp,LOCATION_EXTRA+LOCATION_MZONE+LOCATION_GRAVE,0,1,c,check)
end
-- 可装备怪兽过滤函数：满足其一即可——①非怪兽区或表侧表示的4星以外「大贤者」怪兽；②满足墓地4种额外怪兽条件时的额外卡组非「大贤者」融合/同调/超量/连接怪兽。【真实缺陷/YGO382】缺少 not c:IsForbidden() 校验。
function c7548747.eqfilter(c,check)
	return (c:IsFaceup() or not c:IsLocation(LOCATION_MZONE)) and c:IsSetCard(0x150) and c:IsType(TYPE_MONSTER) and not c:IsLevel(4)
		or check and c:IsLocation(LOCATION_EXTRA) and not c:IsSetCard(0x150) and c:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK)
end
-- 墓地计数辅助过滤函数：检查卡片是否属于「大贤者」(0x150)且具有指定额外怪兽种类。
function c7548747.gfilter(c,type)
	return c:IsSetCard(0x150) and c:IsType(type)
end
-- 墓地条件检查辅助函数：检查自己墓地是否存在至少1只指定种类的「大贤者」怪兽。
function c7548747.check(tp,type)
	-- 检查自己墓地是否存在符合 gfilter 且属于指定 type（融合/同调/超量/连接）的卡。
	return Duel.IsExistingMatchingCard(c7548747.gfilter,tp,LOCATION_GRAVE,0,1,nil,type)
end
-- 发动与对象检查函数：计算墓地是否集齐4种额外怪兽（check），校验对象转移与魔法·陷阱区空位（若从手卡发动需预留自身1格），并确认存在合法目标。
function c7548747.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local check=c7548747.check(tp,TYPE_FUSION) and c7548747.check(tp,TYPE_SYNCHRO) and c7548747.check(tp,TYPE_XYZ) and c7548747.check(tp,TYPE_LINK)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c7548747.filter(chkc,tp,check) end
	local b=e:IsHasType(EFFECT_TYPE_ACTIVATE) and not e:GetHandler():IsLocation(LOCATION_SZONE)
	-- 获取自己魔法·陷阱区当前的可用空格数量。
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if b then ft=ft-1 end
	if chk==0 then return ft>0
		-- 确认自己怪兽区存在至少1只符合 filter 条件且可成为对象的「大贤者」怪兽。
		and Duel.IsExistingTarget(c7548747.filter,tp,LOCATION_MZONE,0,1,nil,tp,check) end
	-- 向自己发送选择要装备的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 选择自己场上1只符合条件的「大贤者」怪兽作为装备对象。
	Duel.SelectTarget(tp,c7548747.filter,tp,LOCATION_MZONE,0,1,1,nil,tp,check)
end
-- 发动结算函数：在对象仍有效且魔陷区有空位时重新判定 check，选择1张不受王家长眠之谷影响的候选怪兽装备给对象并施加装备对象限制。
function c7548747.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认对象仍与本效果有联系、处于表侧表示，且自己魔法·陷阱区仍有至少1个空位。
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		local check=c7548747.check(tp,TYPE_FUSION) and c7548747.check(tp,TYPE_SYNCHRO) and c7548747.check(tp,TYPE_XYZ) and c7548747.check(tp,TYPE_LINK)
		-- 向自己发送选择要装备的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 从自己额外卡组·怪兽区·墓地（排除对象自身且经王家长眠之谷过滤）选择1只符合条件的怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c7548747.eqfilter),tp,LOCATION_EXTRA+LOCATION_MZONE+LOCATION_GRAVE,0,1,1,tc,check)
		local ec=g:GetFirst()
		if ec then
			-- 将选中的怪兽作为自己的装备卡装备给对象怪兽，若装备失败则中止。【真实缺陷/YGO382】eqfilter 未校验 not c:IsForbidden()，因 ocgcore field::equip 与 CheckEquipTarget 不检查 STATUS_FORBIDDEN，可能导致受「禁止令」等禁止效果影响的额外卡组/墓地怪兽仍被非法选中并装备；应在 eqfilter 中补充 not c:IsForbidden() 校验。
			if not Duel.Equip(tp,ec,tc) then return end
			-- （将选中的怪兽当作装备卡使用给作为对象的怪兽装备，为其附加绑定原对象的装备限制效果）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetLabelObject(tc)
			e1:SetValue(c7548747.eqlimit)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			ec:RegisterEffect(e1)
		end
	end
end
-- 装备限制判定函数：仅允许装备给通过 LabelObject 绑定的原对象怪兽。
function c7548747.eqlimit(e,c)
	return c==e:GetLabelObject()
end
