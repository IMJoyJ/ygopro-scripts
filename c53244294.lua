--No.57 奮迅竜トレスラグーン
-- 效果：
-- 4星怪兽×3
-- ①：这张卡特殊召唤成功时，以对方场上1只表侧表示怪兽为对象才能发动。这张卡的攻击力上升那只怪兽的攻击力数值。
-- ②：对方场上的卡数量比自己场上的卡多的场合，把这张卡1个超量素材取除，指定没有使用的怪兽区域或者没有使用的魔法与陷阱区域1处才能发动。这张卡得到以下效果。
-- ●只要这张卡在怪兽区域存在，指定的区域不能使用。
function c53244294.initial_effect(c)
	-- 添加超量召唤手续：4星怪兽×3
	aux.AddXyzProcedure(c,nil,4,3)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤成功时，以对方场上1只表侧表示怪兽为对象才能发动。这张卡的攻击力上升那只怪兽的攻击力数值。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(53244294,0))  --"攻击上升"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(c53244294.atktg)
	e1:SetOperation(c53244294.atkop)
	c:RegisterEffect(e1)
	-- ②：对方场上的卡数量比自己场上的卡多的场合，把这张卡1个超量素材取除，指定没有使用的怪兽区域或者没有使用的魔法与陷阱区域1处才能发动。这张卡得到以下效果。●只要这张卡在怪兽区域存在，指定的区域不能使用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(53244294,1))  --"区域封锁"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c53244294.zcon)
	e2:SetCost(c53244294.zcost)
	e2:SetTarget(c53244294.ztg)
	e2:SetOperation(c53244294.zop)
	c:RegisterEffect(e2)
end
-- 在全局表记录本卡为「No.57」
aux.xyz_number[53244294]=57
-- ①效果发动与取对象检测函数：选取对方怪兽区1只表侧表示怪兽为对象
function c53244294.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 检查对方怪兽区是否存在至少1只可作为对象的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家选择对方怪兽区1只表侧表示怪兽作为效果对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
end
-- ①效果处理函数：若自身与对象仍表侧表示并与本效果关联，使自身攻击力上升对象当前的攻击力数值
function c53244294.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取①效果连锁中指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 这张卡的攻击力上升那只怪兽的攻击力数值。（创建仅作用于自身的攻击力上升效果，包含 RESET_DISABLE，符合官方 FAQ 18191）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(tc:GetAttack())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
-- ②效果发动条件函数：比较对方场上与自己场上的卡数量
function c53244294.zcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查对方场上的卡总数是否严格大于自己场上的卡总数
	return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)
end
-- ②效果代价函数：检查并取除这张卡1个超量素材作为发动代价
function c53244294.zcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②效果目标与区域指定函数：检查双方场上是否存在至少1处未使用的主要怪兽区或魔陷区，并在发动时指定其中1处
function c53244294.ztg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计自己主要怪兽区未使用的可用空格数
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE,PLAYER_NONE,0)
		-- 累加对方主要怪兽区未使用的可用空格数
		+Duel.GetLocationCount(1-tp,LOCATION_MZONE,PLAYER_NONE,0)
		-- 累加自己魔陷区（不含场地区）未使用的可用空格数
		+Duel.GetLocationCount(tp,LOCATION_SZONE,PLAYER_NONE,0)
		-- 累加对方魔陷区（不含场地区）未使用的可用空格数，确认总空位大于0
		+Duel.GetLocationCount(1-tp,LOCATION_SZONE,PLAYER_NONE,0)>0 end
	-- 让玩家在双方未使用的主要怪兽区或魔陷区（0xe000e0 排除额外怪兽区）中选择1处要封锁的区域位掩码
	local dis=Duel.SelectDisableField(tp,1,LOCATION_ONFIELD,LOCATION_ONFIELD,0xe000e0)
	e:SetLabel(dis)
	-- 向客户端发送区域提示高亮被指定的格子
	Duel.Hint(HINT_ZONE,tp,dis)
end
-- ②效果处理函数：将发动时记录的区域位掩码按玩家视角转换后，为这张卡注册永续的区域封锁效果
function c53244294.zop(e,tp,eg,ep,ev,re,r,rp)
	local zone=e:GetLabel()
	if tp==1 then
		zone=((zone&0xffff)<<16)|((zone>>16)&0xffff)
	end
	-- 这张卡得到以下效果。●只要这张卡在怪兽区域存在，指定的区域不能使用。（注意：第72行 EFFECT_FLAG_CANNOT_DISABLE 与第74行 RESET_DISABLE 自相矛盾，见第74行诊断）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_DISABLE_FIELD)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetValue(zone)
	-- 真实缺陷（YGO102）：e1 同时设置了 EFFECT_FLAG_CANNOT_DISABLE（第72行）与本行 RESET_DISABLE，二者自相矛盾；经核查 ocgcore 源码（effect.cpp:630-639、field.cpp:2065-2066），effect::reset 处理 RESET_DISABLE 时完全不检查 EFFECT_FLAG_CANNOT_DISABLE，因此当本卡变成 STATUS_DISABLED 时 e1 仍会被永久移除。按官方补充信息 cid=10704，②的「●」是本卡得到的永续效果；若意图是被无效后永久失去该获得效果应移除 EFFECT_FLAG_CANNOT_DISABLE，若意图是仅无效期间暂不生效、无效结束后恢复则两者均应移除
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	e:GetHandler():RegisterEffect(e1)
end
