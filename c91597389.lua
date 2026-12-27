--ゲットライド！
-- 效果：
-- 选择自己墓地存在的1只同盟怪兽，给自己场上表侧表示存在的可以装备的怪兽装备。
function c91597389.initial_effect(c)
	-- 选择自己墓地存在的1只同盟怪兽，给自己场上表侧表示存在的可以装备的怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c91597389.target)
	e1:SetOperation(c91597389.operation)
	c:RegisterEffect(e1)
end
c91597389.has_text_type=TYPE_UNION
-- 过滤函数：筛选墓地中可作为同盟装备且己方场上存在可被其装备的怪兽的同盟怪兽（缺陷：未检查 not c:IsForbidden()，禁止令适用时仍会选出被宣言的卡）。
function c91597389.filter(c,tp)
	-- 检查卡片是否为同盟怪兽，且自己怪兽区存在至少1只满足 filter2 的表侧表示怪兽。
	return c:IsType(TYPE_UNION) and Duel.IsExistingMatchingCard(c91597389.filter2,tp,LOCATION_MZONE,0,1,nil,c)
end
-- 过滤函数：筛选自己场上表侧表示且满足同盟怪兽 eqc 的装备对象与装备条件检查的怪兽。
function c91597389.filter2(c,eqc)
	-- 检查卡片是否为表侧表示、是否符合 eqc 的同盟装备对象（CheckUnionTarget）以及能否执行同盟装备（CheckUnionEquip）。
	return c:IsFaceup() and eqc:CheckUnionTarget(c) and aux.CheckUnionEquip(eqc,c)
end
-- 发动时的目标检查与取对象函数：校验己方魔陷区可用空位与墓地是否存在符合条件的同盟怪兽，并取其1只作为对象。
function c91597389.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c91597389.filter(chkc,tp) end
	-- 发动合法性检查：确认自己魔陷区剩余可用格子数大于所需空位（若本卡已在魔陷区则发动后可腾出或已占格，否则发动时自身会占1格故需超过1格）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>(e:GetHandler():IsLocation(LOCATION_SZONE) and 0 or 1)
		-- 并且检查自己墓地是否存在至少1只满足 filter 条件的同盟怪兽可作为对象。
		and Duel.IsExistingTarget(c91597389.filter,tp,LOCATION_GRAVE,0,1,nil,tp) end
	-- 向自己发送选择提示：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己墓地选择1只满足 filter 条件的同盟怪兽作为连锁对象。
	local g=Duel.SelectTarget(tp,c91597389.filter,tp,LOCATION_GRAVE,0,1,1,nil,tp)
	-- 设置连锁操作信息：本次效果涉及将1张卡移出墓地（CATEGORY_LEAVE_GRAVE），用于王家长眠之谷等效果判定。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- 效果处理函数：若墓地对象仍与效果有联系且自己魔陷区有空位，则选择自己场上1只符合条件的怪兽并将该同盟怪兽作为同盟装备其上。
function c91597389.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选取的墓地对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认该对象卡仍与当前效果保持联系（未离墓）且自己魔陷区仍有可用空位。
	if tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 向自己发送选择提示：请选择表侧表示的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		-- 让玩家从自己怪兽区选择1只满足 filter2 条件的表侧表示怪兽。
		local g=Duel.SelectMatchingCard(tp,c91597389.filter2,tp,LOCATION_MZONE,0,1,1,nil,tc)
		local tc2=g:GetFirst()
		-- 【脚本缺陷/YGO382】确认选到目标怪兽 tc2 且满足 CheckUnionEquip 后执行 Duel.Equip 装备，但此处与 filter 均缺少 not tc:IsForbidden() 校验。由于 ocgcore 的 field::equip（operations.cpp）及 CheckEquipTarget 不检查 STATUS_FORBIDDEN，违背禁止令裁定（fid=14185/14310），被禁止令宣言的怪兽仍会被违规置入场上装备；应在 filter 或此处补充 not c:IsForbidden() 检查。
		if tc2 and aux.CheckUnionEquip(tc,tc2) and Duel.Equip(tp,tc,tc2) then
			-- 将装备成功后的同盟怪兽赋予同盟装备状态（aux.SetUnionState）。
			aux.SetUnionState(tc)
		end
	end
end
